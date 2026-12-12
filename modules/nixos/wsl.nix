{
  inputs,
  pkgs,
  config,
  lib,
  ...
}:
let
  wsldpi = lib.toString config.niceeli.wsldpi;
in
{
  imports = [
    ./options.nix
    inputs.nixos-wsl.nixosModules.default
  ];

  wsl = {
    enable = true;
    defaultUser = "niceeli";

    interop = {
      includePath = true;
      register = true;
    };

    useWindowsDriver = true;

    startMenuLaunchers = true;

    wslConf.automount = {
      enabled = true;
      mountFsTab = true;
    };

    docker-desktop.enable = true;

    extraBin = with pkgs; [
      { src = "${coreutils}/bin/install"; }
      { src = "${coreutils}/bin/mv"; }
      { src = "${coreutils}/bin/test"; }
    ];
  };
  environment = {
    variables = {
      PULSE_SERVER = "unix:/mnt/wslg/PulseServer"; # also audio :(
      WINIT_X11_SCALE_FACTOR = wsldpi;
    };
    # audio... [:(]
    etc."asound.conf".text = ''
      pcm_type.pulse { lib "${pkgs.alsa-plugins}/lib/alsa-lib/libasound_module_pcm_pulse.so" }
      ctl_type.pulse { lib "${pkgs.alsa-plugins}/lib/alsa-lib/libasound_module_ctl_pulse.so" }
      pcm.!default { type pulse }
      ctl.!default { type pulse }
    '';

    systemPackages = [ pkgs.wsl-open ];
  };

  home-manager.users.niceeli.niceeli = {
    wsl.enable = true;
    dpi = config.niceeli.wsldpi;
  };
}
