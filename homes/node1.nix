{ pkgs, ... }:
{
  home.stateVersion = "26.05";
  programs.nh.enable = true;
  niceeli.profile = "server";

  targets.genericLinux.enable = true;

  nix = {
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
