{
  inputs,
  config,
  pkgs,
  ...
}:
{
  imports = [
    ./options.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "niceeli"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  programs.nix-ld.enable = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
  };
  programs.fuse = {
    enable = true;
    userAllowOther = true;
  };

  environment.systemPackages = with pkgs; [
    git
    git-lfs
    vim
    wget
    curl
    xdg-utils
    fuse
    fuse3
    appimage-run
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.niceeli = {
      imports = [ inputs.self.homeModules.default ];
      niceeli.gpgKey = config.niceeli.gpgKey;
      home.stateVersion = config.system.stateVersion;
    };
  };

  time.timeZone = "America/Toronto";
}
