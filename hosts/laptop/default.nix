{
  imports = [
    ../../modules/nixos/base.nix
    ../../modules/nixos/wsl.nix
  ];

  networking.hostName = "laptop";
  niceeli.gpgKey = "61155ECC15967307";
  system.stateVersion = "26.05";
}
