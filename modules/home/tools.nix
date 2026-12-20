{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [ inputs.ff.homeManagerModules.default ];

  programs = {
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };

  }
  // lib.optionalAttrs (!config.niceeli.isServer) {
    yazi = {
      enable = true;
      enableNushellIntegration = true;
    };

    kitty = {
      enable = true;
      font = {
        package = pkgs.departure-mono;
        name = "DepartureMono Regular";
        size = 14 * config.niceeli.dpi;
      };
      settings = {
        remember_window_size = "no";
        initial_window_width = "140c";
        initial_window_height = "35c";
        shell = "${pkgs.nushell}/bin/nu";
      };
    };

    ff = {
      enable = true;
      ffmpegPackage = if config.niceeli.ff-full then pkgs.ffmpeg-full else null;
    };
  };
}
