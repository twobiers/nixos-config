# Interactive zsh: plugins, history, prompt and the tools that hook into it.
# Shell code lives in the *.zsh files next to this one.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.shell;

  # trapd00r/LS_COLORS, converted once at build time instead of on every shell start.
  lsColors = pkgs.runCommand "ls-colors.zsh" { } ''
    ${pkgs.coreutils}/bin/dircolors -b ${inputs.ls-colors}/LS_COLORS > $out
  '';

  batPreview = "bat --style=numbers --color=always --line-range :500 {}";
in
{
  options.my.shell.enable = lib.mkEnableOption "zsh managed by Home Manager";

  config = lib.mkIf cfg.enable {
    home.sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.scripts"
      "$HOME/.cargo/bin"
    ];

    home.sessionVariables = {
      EDITOR = "micro";
      VISUAL = "micro";
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      MANROFFOPT = "-c";
    };

    # Same for apps started from the desktop, not a shell.
    systemd.user.sessionVariables = {
      EDITOR = "micro";
      VISUAL = "micro";
    };

    home.packages = [ pkgs.zsh-completions ];

    programs.zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";
      defaultKeymap = "emacs";

      # Debian's /etc/zsh/zshrc runs compinit too; once is enough.
      envExtra = ''
        skip_global_compinit=1
      '';

      history = {
        path = "${config.xdg.stateHome}/zsh/history";
        size = 350000;
        save = 290000;
        extended = true;
        expireDuplicatesFirst = true;
        ignoreAllDups = true;
        share = true;
      };

      setOptions = [
        "HIST_VERIFY"
        "ALWAYS_TO_END"
        "COMPLETE_IN_WORD"
        "HASH_LIST_ALL"
        "HASH_EXECUTABLES_ONLY"
        "LIST_AMBIGUOUS"
        "LIST_PACKED"
        "NO_LIST_TYPES"
        "AUTO_MENU"
        "NO_CORRECT"
        "NO_CORRECT_ALL"
      ];

      autosuggestion = {
        enable = true;
        strategy = [
          "history"
          "completion"
        ];
        highlight = "fg=240";
      };

      fastSyntaxHighlighting.enable = true;

      plugins = [
        # Oh My Zsh's git aliases (gp, gst, gco, ...); its lib/git.zsh
        # provides git_current_branch, which several of them call.
        {
          name = "omz-lib-git";
          src = pkgs.oh-my-zsh;
          file = "share/oh-my-zsh/lib/git.zsh";
        }
        {
          name = "omz-git";
          src = pkgs.oh-my-zsh;
          file = "share/oh-my-zsh/plugins/git/git.plugin.zsh";
        }
        # Host completion from ~/.ssh/config, and sc-*/scu-* systemctl aliases.
        {
          name = "omz-ssh";
          src = pkgs.oh-my-zsh;
          file = "share/oh-my-zsh/plugins/ssh/ssh.plugin.zsh";
        }
        {
          name = "omz-systemd";
          src = pkgs.oh-my-zsh;
          file = "share/oh-my-zsh/plugins/systemd/systemd.plugin.zsh";
        }
        # Podman aliases and completion; does nothing where podman (apt) isn't installed.
        {
          name = "omz-podman";
          src = pkgs.oh-my-zsh;
          file = "share/oh-my-zsh/plugins/podman/podman.plugin.zsh";
        }
        {
          name = "you-should-use";
          src = pkgs.zsh-you-should-use;
          file = "share/zsh/plugins/you-should-use/you-should-use.plugin.zsh";
        }
      ];

      shellAliases = {
        g = "git";
        d = "docker";
        cat = "bat --style=plain --paging=never";
        ls = "eza";
        l = "eza -abghHlS --git --group-directories-first";
        ll = "eza -abghHlS --git --group-directories-first";
        fp = "fzf --preview '${batPreview}'";
      };

      initContent = lib.mkMerge [
        # Oh My Zsh plugins (kubectl, podman) generate completions into
        # $ZSH_CACHE_DIR/completions; it must be on fpath before compinit (570).
        (lib.mkOrder 550 ''
          ZSH_CACHE_DIR="${config.xdg.cacheHome}/ohmyzsh"
          mkdir -p "$ZSH_CACHE_DIR/completions"
          fpath+=("$ZSH_CACHE_DIR/completions")
        '')

        # fzf-tab: after compinit (570), before autosuggestions wraps widgets (700).
        (lib.mkOrder 600 ''
          # Its compiled module only loads into Nix's zsh (the login shell).
          source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
          zstyle ':fzf-tab:*' fzf-pad 6
        '')

        (lib.mkOrder 710 ''
          ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
          ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(bracketed-paste)
          # Movement widgets from keybindings.zsh accept suggestions like the stock ones.
          ZSH_AUTOSUGGEST_ACCEPT_WIDGETS+=(deselect-forward-char deselect-end-of-line)
          ZSH_AUTOSUGGEST_PARTIAL_ACCEPT_WIDGETS+=(deselect-forward-word)
        '')

        # Widgets must exist before fast-syntax-highlighting loads (1200).
        (lib.mkOrder 1000 ''
          PROMPT_EOL_MARK=""
          source ${lsColors}
          source ${./keybindings.zsh}
          source ${./functions.zsh}

          # Inside VS Code's terminal, open files in the running window.
          [[ $TERM_PROGRAM == vscode ]] && (( $+commands[code] )) && export EDITOR="code --wait"

          # Hooks for tools that may not be installed on every host.
          (( $+commands[devenv] )) && eval "$(devenv hook zsh)"
          (( $+commands[pass-cli] )) && source <(pass-cli completions zsh)
          (( $+commands[chezmoi] )) && source <(chezmoi completion zsh)
        '')
      ];
    };

    programs.starship.enable = true;
    xdg.configFile."starship.toml".source = ./starship.toml;

    programs.zoxide.enable = true;

    programs.fzf = {
      enable = true;
      defaultCommand = "fd --type f --strip-cwd-prefix --color=always";
      defaultOptions = [
        "--ansi"
        "--height 40%"
        "--border"
      ];
      fileWidget = {
        command = "fd --type f --strip-cwd-prefix --color=always";
        options = [ "--preview '${batPreview}'" ];
      };
      historyWidget.options = [ "--no-preview" ];
    };

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
