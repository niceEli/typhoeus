{ config, lib, ... }:
lib.mkIf config.niceeli.wsl.enable {
  programs.nixvim.globals.clipboard =
    let
      paste = [
        "powershell.exe"
        "-NoProfile"
        "-Command"
        "[Console]::Out.Write((Get-Clipboard -Raw).Replace(\"`r\", \"\"))"
      ];
    in
    {
      name = "WSL Clipboard";
      copy = {
        "+" = [ "clip.exe" ];
        "*" = [ "clip.exe" ];
      };
      paste = {
        "+" = paste;
        "*" = paste;
      };
      cache_enabled = false;
    };

  programs.tmux.extraConfig = lib.mkAfter ''
    bind -T copy-mode-vi y send -X copy-pipe-and-cancel "clip.exe"
  '';

  programs.nushell = {
    shellAliases = {
      scoop = "pwsh.exe C:/Users/niceEli/scoop/shims/scoop.ps1";
      winget = "winget.exe";
      choco = "choco.exe";
      wsl = "wsl.exe";
      mpv = "mpv.exe";
      ffmpeg = "ffmpeg.exe";
      ffplay = "ffplay.exe";
      ffprobe = "ffprobe.exe";
      pwsh = "pwsh.exe";
    };

    extraConfig = lib.mkAfter ''
      $env.config.hooks.command_not_found = {|cmd|
        let exe = $"($cmd).exe"
        if (which $exe | is-empty) == false {
          $"did you mean ($exe)?"
        }
      }
    '';
  };
}
