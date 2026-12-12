{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.sessionVariables = {
    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
    GRADLE_USER_HOME = "${config.xdg.dataHome}/gradle";
    DOCKER_CONFIG = "${config.xdg.configHome}/docker";
    KUBECONFIG = "${config.xdg.configHome}/kube/config";
  };

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];

  programs = {
    nushell = {
      enable = true;
      loadSessionVariables = true;

      settings.edit_mode = "vi";

      shellAliases = {
        q = "exit";
        ll = "ls -l";
        nd = "nix develop -c nu";
        e = "nvim";
        t = "tmux";
      };

      extraConfig = ''
        $env.config.hooks.pre_execution = [
          {||
            let size = (term size)
            $env.COLUMNS = $size.columns
            $env.LINES = $size.rows
          }
        ]

        def nix-develop [...args] {
          nix develop ...$args -c nu
        }
      '';
    };

    bash = {
      enable = true;
      initExtra = lib.mkIf config.niceeli.autostartNushell ''
        if [[ $(ps --no-header --pid=$PPID --format=comm) != "nu" ]] && [[ -z "$BASH_EXECUTION_STRING" ]]; then
          shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
          exec ${pkgs.nushell}/bin/nu $LOGIN_OPTION
        fi
      '';
    };

    zoxide = {
      enable = true;
      enableNushellIntegration = true;
      options = [ "--cmd cd" ];
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableNushellIntegration = true;
    };

    atuin = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
