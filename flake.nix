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
            ./homes/server.nix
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
          server = mkHome { };
          server-aarch64 = mkHome { system = "aarch64-linux"; };

          node1 = mkHome { modules = [ ./homes/node1.nix ]; }; # node1.sashasen.stream
        };
      };

      perSystem =
        { pkgs, ... }:
        {
          formatter = pkgs.nixfmt;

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
