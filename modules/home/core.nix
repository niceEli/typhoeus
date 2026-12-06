{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.niceeli;
in
{
  xdg = {
    enable = true;
    userDirs = lib.mkIf (!cfg.isServer) {
      enable = true;
      createDirectories = true;
    };
  };

  home = {
    username = lib.mkDefault "niceeli";
    homeDirectory = lib.mkDefault "/home/niceeli";

    packages =
      with pkgs;
      [
        ripgrep
        fd
        jq
        btop
        fastfetch
        lazygit
      ]
      ++ lib.optionals (!cfg.isServer) [
        subversion
        act
      ];
  };

  programs = {
    home-manager.enable = true;
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
