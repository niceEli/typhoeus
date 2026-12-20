{ config, lib, ... }:
{
  options.niceeli = {
    profile = lib.mkOption {
      type = lib.types.enum [
        "full"
        "server"
      ];
      default = "full";
      description = ''
        full: Everything
        server: Less stuff (Like for sashasen)
      '';
    };

    isServer = lib.mkOption {
      type = lib.types.bool;
      readOnly = true;
      default = config.niceeli.profile == "server";
    };

    wsl.enable = lib.mkEnableOption "WSL integration (clip.exe clipboard, *.exe aliases)";

    gpgKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "GPG key ID for default-key and commit signing. null disables gpg and signing.";
    };

    autostartNushell = lib.mkOption {
      type = lib.types.bool;
      default = !config.niceeli.isServer;
      description = "Make interactive bash exec into nushell.";
    };

    dpi = lib.mkOption {
      type = lib.types.float;
      default = 1.0;
      description = "The DPI of the screen (decimal)";
    };

    ff-full = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Use ffmpeg-full for ff";
    };
  };
}
