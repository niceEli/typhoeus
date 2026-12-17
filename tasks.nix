{ pkgs, ... }:

let
  mkTask = name: description: deps: script: {
    type = "app";
    program = pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = deps;
      text = script;
    };
    meta.description = description;
  };

in
{
  apps = rec {
    switch = mkTask "switch" "Build and activate the NixOS configuration." [ pkgs.nh ] ''
      nh os switch . -H "''${HOST:-$(hostname)}" "$@"
    '';

    boot = mkTask "boot" "Build and activate the NixOS configuration for the next boot." [ pkgs.nh ] ''
      nh os boot . -H "''${HOST:-$(hostname)}" "$@"
    '';

    update =
      mkTask "update" "Update flake inputs, then build and activate the NixOS configuration." [ pkgs.nh ]
        ''
          nh os switch . -H "''${HOST:-$(hostname)}" -u "$@"
        '';

    update-boot =
      mkTask "update-boot" "Update flake inputs, then build the NixOS configuration for the next boot."
        [ pkgs.nh ]
        ''
          nh os boot . -H "''${HOST:-$(hostname)}" -u "$@"
        '';

    # NixOS-WSL + newer nixpkgs: the `binsh` activation snippet builds /.bin.tmp and
    # mv's it over /bin. If a stale /.bin.tmp is left over from an older generation,
    # such as from originally setting up wsl, or /bin is a symlink/file instead
    # of a real dir, that mv fails with "cannot overwrite non-directory '/bin'
    # with directory '/.bin.tmp'" and the whole activation is aborted.
    #
    # This is very upsetting that it happens, since this is considered not "pure"
    # however what else can I do?
    wsl-fix-bin-FUmicrosoft = mkTask "wsl-fix-bin-FUmicrosoft" "Fix wsl bin from breaking" [ ] ''
      sudo rm -rf /.bin.tmp

      if [ -L /bin ] || [ -f /bin ]; then
        sudo rm -f /bin
      fi

      echo "Cleaned up. Now re-run: nix run .#switch (or .#update)"
    '';

    bootstrap =
      mkTask "bootstrap"
        "Build and activate the NixOS configuration using the initial FlakeHub cache setup."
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

    home-switch =
      mkTask "home-switch" "Build and activate the Home Manager configuration." [ pkgs.nh ]
        ''
          nh home switch . -c "''${HOME_CFG:-$(hostname -s)}" "$@"
        '';

    home-bootstrap =
      mkTask "home-bootstrap"
        "Install and activate the Home Manager configuration directly from its upstream flake."
        [ pkgs.nix ]
        ''
          nix run home-manager/master -- switch \
            --flake ".#''${HOME_CFG:-$(hostname -s)}" "$@"
        '';

    determinate-install =
      mkTask "determinate-install" "Install Determinate Nix using the official installation script."
        [
          pkgs.curl
          pkgs.bash
        ]
        ''
          curl --proto '=https' --tlsv1.2 -sSfL \
            https://install.determinate.systems/nix \
            | bash -s -- install "$@"
        '';

    default = switch;
  };
}
