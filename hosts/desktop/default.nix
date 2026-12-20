{
  imports = [
    ../../modules/nixos/base.nix
    ../../modules/nixos/wsl.nix
  ];

  networking.hostName = "desktop";
  niceeli.gpgKey = "CFF4A1D451688F83";
  home-manager.users.niceeli.niceeli.ff-full = true;
  system.stateVersion = "26.05";
}
