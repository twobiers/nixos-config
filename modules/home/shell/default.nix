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

  # fzf-tab without its compiled module: the module is built against Nix's zsh
  # and fails to load into a distro zsh (glibc mismatch). The plugin falls
  # back to a pure-zsh implementation.
  fzfTab = pkgs.runCommand "fzf-tab-portable" { } ''
    cp -r ${pkgs.zsh-fzf-tab}/share/fzf-tab $out
    chmod -R u+w $out
    rm -rf $out/modules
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
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      MANROFFOPT = "-c";
    };

    home.packages = with pkgs; [
      micro
      zsh-completions
    ];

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
        # fzf-tab: after compinit (570), before autosuggestions wraps widgets (700).
        (lib.mkOrder 600 ''
          source ${fzfTab}/fzf-tab.plugin.zsh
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

          # Tools still installed outside Nix; hooked in only if present.
          (( $+commands[mise] )) && eval "$(mise activate zsh)"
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
