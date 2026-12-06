{ config, lib, ... }:
lib.mkIf (!config.niceeli.isServer) {
  programs = {
    yazi = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
