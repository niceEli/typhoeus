{
  description = "niceeli's configuration flake";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1"; # "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";

    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    compile-mode-nvim = {
      url = "github:ej-shafran/compile-mode.nvim";
      flake = false;
    };
  };

  outputs =
    inputs@{ flake-parts, nixpkgs, ... }:
    let
      mkHost =
        name:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            inputs.determinate.nixosModules.default # Determinate Nix (determinate-nixd)
            ./hosts/${name}
          ];
        };

      mkHome =
        {
          system ? "x86_64-linux",
          username ? "niceeli",
          modules ? [ ],
        }:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./modules/home
            {
              home.username = username;
              home.homeDirectory = if username == "root" then "/root" else "/home/${username}";
            }
          ]
          ++ modules;
        };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
      ];

      flake = {
        nixosConfigurations = {
          desktop = mkHost "desktop";
          laptop = mkHost "laptop";
        };

        homeConfigurations = {
          node1 = mkHome { modules = [ ./homes/node1.nix ]; }; # node1.sashasen.stream
        };
      };

      perSystem =
        { pkgs, ... }:
        {
          formatter = pkgs.nixfmt-tree;
          apps =
            let
              mkTask =
                name: deps: script:
                pkgs.writeShellApplication {
                  inherit name;
                  runtimeInputs = deps;
                  text = script;
                };
            in
            {
              switch.program = mkTask "switch" [ pkgs.nh ] ''
                nh os switch . -H "''${HOST:-$(hostname)}" "$@"
              '';

              boot.program = mkTask "boot" [ pkgs.nh ] ''
                nh os boot . -H "''${HOST:-$(hostname)}" "$@"
              '';

              update.program = mkTask "update" [ pkgs.nh ] ''
                nh os switch . -H "''${HOST:-$(hostname)}" -u "$@"
              '';

              update-boot.program = mkTask "update-boot" [ pkgs.nh ] ''
                nh os boot . -H "''${HOST:-$(hostname)}" -u "$@"
              '';

              bootstrap.program =
                mkTask "bootstrap"
                  [
                    pkgs.nixos-rebuild
                    pkgs.sudo
                  ]
                  ''
                    sudo nixos-rebuild switch \
                      --flake ".#''${HOST:-$(hostname)}" \
                      --option extra-substituters https://install.determinate.systems \
                      --option extra-trusted-public-keys \
                        cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM= \
                      "$@"
                  '';

              home-switch.program = mkTask "home-switch" [ pkgs.nh ] ''
                nh home switch . -c "''${HOME_CFG:-$(hostname -s)}" "$@"
              '';

              home-bootstrap.program = mkTask "home-bootstrap" [ pkgs.nix ] ''
                nix run home-manager/master -- switch \
                  --flake ".#''${HOME_CFG:-$(hostname -s)}" "$@"
              '';

              determinate-install.program =
                mkTask "determinate-install"
                  [
                    pkgs.curl
                    pkgs.bash
                  ]
                  ''
                    curl --proto '=https' --tlsv1.2 -sSfL \
                      https://install.determinate.systems/nix \
                      | bash -s -- install "$@"
                  '';
            };
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              nixfmt
              nixd
              nil
              lua-language-server
            ];
          };
        };
    };
}
