{ config, lib, ... }:
{
  programs = {
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };

    yazi = lib.mkIf (!config.niceeli.isServer) {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
