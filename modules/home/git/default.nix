# Git. This module is the mechanism; the data (identity, signing key,
# per-directory authors) lives in profiles/.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.git;
  commonSecrets = ../../../secrets/common.yaml;
  gitDir = "${config.xdg.configHome}/git";
in
{
  options.my.git = {
    enable = lib.mkEnableOption "git managed by Home Manager";

    name = lib.mkOption { type = lib.types.str; };
    email = lib.mkOption { type = lib.types.str; };

    signingKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "SSH public key used to sign commits; null disables signing.";
    };

    authorOverrides = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        "gitdir/i:ACME/**" = "author-acme";
      };
      description = ''
        includeIf condition -> name of a secret in secrets/common.yaml under
        `git/`. The secret holds a gitconfig snippet (usually a [user] block)
        that replaces the author inside matching repositories.
      '';
    };

    allowedSigners = lib.mkEnableOption ''
      ~/.ssh/allowed_signers from the secret `ssh/allowed_signers` in
      secrets/common.yaml, so `git log --show-signature` can verify commits
    '';
  };

  config = lib.mkIf cfg.enable {
    # Helper commands, callable as `git aliases`, `git fzf-branch`, `git fzf-checkout`.
    home.packages =
      map
        (
          name:
          pkgs.writeShellApplication {
            inherit name;
            runtimeInputs = with pkgs; [
              git
              fzf
              gawk
              gnused
              gnugrep
              less
            ];
            text = builtins.readFile ./${name}.sh;
          }
        )
        [
          "git-aliases"
          "git-fzf-branch"
          "git-fzf-checkout"
        ];

    sops.secrets =
      lib.mapAttrs' (
        _: secret:
        lib.nameValuePair "git/${secret}" {
          sopsFile = commonSecrets;
          path = "${gitDir}/${secret}.inc";
        }
      ) cfg.authorOverrides
      // lib.optionalAttrs cfg.allowedSigners {
        "ssh/allowed_signers" = {
          sopsFile = commonSecrets;
          path = "${config.home.homeDirectory}/.ssh/allowed_signers";
        };
      };

    programs.git = {
      enable = true;

      signing = lib.mkIf (cfg.signingKey != null) {
        format = "ssh";
        key = "key::${cfg.signingKey}";
        signByDefault = true;
      };

      includes = lib.mapAttrsToList (condition: secret: {
        inherit condition;
        path = config.sops.secrets."git/${secret}".path;
      }) cfg.authorOverrides;

      settings = {
        user = { inherit (cfg) name email; };

        gpg.ssh.allowedSignersFile =
          lib.mkIf cfg.allowedSigners
            config.sops.secrets."ssh/allowed_signers".path;

        core = {
          fsmonitor = true;
          longpaths = true;
        };
        column.ui = "auto";
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        fetch = {
          prune = true;
          pruneTags = true;
          all = true;
        };
        rebase = {
          autoSquash = true;
          autoStash = true;
          updateRefs = true;
        };
        merge.conflictStyle = "zdiff3";
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          mnemonicPrefix = true;
          renames = true;
        };
        rerere.enabled = true;
        branch.sort = "-committerdate";
        tag.sort = "version:refname";
        log.date = "iso";

        # SSH instead of HTTPS, plus gh:owner/repo and gl:owner/repo shorthands.
        url = {
          "git@github.com:".insteadOf = [
            "https://github.com/"
            "gh:"
          ];
          "git@gitlab.com:".insteadOf = [
            "https://gitlab.com/"
            "gl:"
          ];
        };

        alias = {
          c = "commit --verbose";
          ca = "commit -a --verbose";
          cm = "commit -m";
          cam = "commit -a -m";
          cane = "commit --amend --no-edit";

          d = "diff";
          dc = "diff --cached";
          ds = "diff --staged";

          s = "status -s";

          l = "log --pretty=format:'%C(yellow)%h %ad%Cred%d %Creset%s%Cblue [%cn]' --decorate --date=short";
          ll = "log --graph --topo-order --decorate --all --boundary --date=short --abbrev-commit --pretty=format:'%Cgreen%ad %Cred%h%Creset -%C(yellow)%d%Creset %s %Cblue[%cn]%Creset %Cblue%G?%Creset'";
          # Table view of the whole graph. Needs `!` because it pipes through other commands.
          lll = ''!git log --graph --topo-order --boundary --decorate --all --date=iso8601-strict --no-abbrev-commit --abbrev=40 --pretty=format:'␟%ad␟%h␟%s␟%cn <%ce>␟%G?' | git name-rev --stdin --always --name-only | awk 'BEGIN { FS="␟"; OFS="␟"; } { $4 = substr($4, 1, 50); print $0; }' | column -s'␟' -t'';
          yolo = "!git add -A && git commit -m \"$(curl --silent --fail http://whatthecommit.com/index.txt)\"";
          change-commits = "!f() { VAR=$1; OLD=$2; NEW=$3; shift 3; git filter-branch --env-filter \"if [[ \\\"$`echo $VAR`\\\" = '$OLD' ]]; then export $VAR='$NEW'; fi\" $@; }; f";
          gfx = "!git commit --fixup $(git log $(git merge-base main HEAD)..HEAD --oneline | fzf | cut -d\" \" -f1)";
        };
      };
    };

    # Global excludes, written to ~/.config/git/ignore (git's default location).
    programs.git.ignores = [
      "node_modules/"
      ".env"
      ".env.local"
      ".env.development.local"
      ".env.test.local"
      ".env.production.local"
      ".envrc"
      ".direnv/"
      ".devenv"
      ".DS_Store"
      "**/.claude/settings.local.json"
    ];

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options.navigate = true;
    };
  };
}
