{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.niceeli;
  hasKey = cfg.gpgKey != null;
in
{
  programs = {
    gpg = lib.mkIf hasKey {
      enable = true;
      settings.default-key = cfg.gpgKey;
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Eli Cardoso-Grdovic";
          email = "tape-infix.3m@icloud.com";
        };

        init.defaultBranch = "master";

        core = {
          autocrlf = "input";
          eol = "lf";
          editor = "nvim";
          pager = "less -FRX";
          whitespace = "trailing-space,space-before-tab";
        };

        push = {
          default = "simple";
          autoSetupRemote = true;
          followTags = true;
        };

        fetch = {
          prune = true;
          pruneTags = true;
        };

        pull.rebase = true;

        diff = {
          algorithm = "histogram";
          colorMoved = "zebra";
          mnemonicPrefix = true;
          renames = true;
        };

        difftool = {
          prompt = false;
          nvimdiff.layout = "diff2";
        };

        merge = {
          tool = "nvimdiff";
          conflictStyle = "zdiff3";
        };

        mergetool = {
          prompt = false;
          nvimdiff = {
            layout = "LOCAL,BASE,REMOTE / MERGED";
            write = true;
          };
        };

        commit.verbose = true;

        status = {
          branch = true;
          showStash = true;
          showUntrackedFiles = "all";
        };

        color = {
          ui = "auto";
          diff = "auto";
          status = "auto";
          branch = "auto";
        };

        alias = {
          st = "status -sb";
          co = "checkout";
          sw = "switch";
          br = "branch";
          ci = "commit";
          amend = "commit --amend --no-edit";
          unstage = "restore --staged";
          undo = "reset --soft HEAD~1";
          last = "log -1 HEAD --stat";
          graph = "log --graph --oneline --decorate --all";
          lg = "log --graph --pretty=format:'%C(auto)%h %d %s %C(dim)(%cr) %C(bold blue)<%an>' --all";
          aliases = "config --get-regexp '^alias\\.'";
        };

        help.autocorrect = "prompt";
        rerere.enabled = true;
        rerere.autoupdate = true;
      };

      signing = lib.mkIf hasKey {
        key = cfg.gpgKey;
        signByDefault = true;
      };
    };

    gh.enable = !cfg.isServer;
  };

  services.gpg-agent = lib.mkIf hasKey {
    enable = true;
    pinentry.package = pkgs.pinentry-curses;
  };
}
