{ lib, ... }:
{
  options.niceeli.gpgKey = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = ''
      GPG key ID used as the default gpg key and for git commit signing.
      null disables gpg/signing.
    '';
  };

  options.niceeli.wsldpi = lib.mkOption {
    type = lib.types.float;
    default = 1.25;
    description = ''
      The DPI of the monitor (1 = 100%)
    '';
  };
}
