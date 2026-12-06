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
}
