{ pkgs, ... }:
{
  home.stateVersion = "26.05";
  programs.nh.enable = true;
  niceeli.profile = "server";

  targets.genericLinux.enable = true;

  # this is because alpine is openrc (it errors without it)
  systemd.user.enable = false;

  nix = {
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
