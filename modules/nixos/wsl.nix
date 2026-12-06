{ inputs, pkgs, ... }:
{
  imports = [ inputs.nixos-wsl.nixosModules.default ];

  wsl = {
    enable = true;
    defaultUser = "niceeli";

    interop = {
      includePath = true;
      register = true;
    };

    useWindowsDriver = true;

    wslConf.automount = {
      enabled = true;
      mountFsTab = true;
    };

    docker-desktop.enable = true;

    extraBin = with pkgs; [
      { src = "${coreutils}/bin/install"; }
      { src = "${coreutils}/bin/mv"; }
      { src = "${coreutils}/bin/test"; }
    ];
  };

  environment.systemPackages = [ pkgs.wsl-open ];

  home-manager.users.niceeli.niceeli.wsl.enable = true;
}
