# kitty terminal. Part of the desktop module; theme from nixpkgs' kitty-themes.
{ config, lib, ... }:
let
  cfg = config.my.kitty;
in
{
  options.my.kitty.enable = lib.mkEnableOption "kitty terminal";

  config = lib.mkIf cfg.enable {
    programs.kitty = {
      enable = true;
      themeFile = "GitHub_Dark";
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 12;
      };

      settings = {
        linux_display_server = "wayland";
        wayland_titlebar_color = "system";
        enable_audio_bell = false;
        scrollback_pager = "bat";
        # Dim unfocused windows a little (shaders/dim-inactive-lighter.pipeline).
        custom_shaders = "dim-inactive-lighter";
      };

      keybindings = {
        "ctrl+plus" = "change_font_size all +2.0";
        "ctrl+minus" = "change_font_size all -2.0";
        "ctrl+0" = "change_font_size all 0";

        "alt+left" = "neighboring_window left";
        "alt+down" = "neighboring_window down";
        "alt+right" = "neighboring_window right";
        "alt+up" = "neighboring_window up";

        "kitty_mod+c" = "copy_to_clipboard";
        "kitty_mod+v" = "paste_from_clipboard";
        "kitty_mod+d" = "launch --cwd=current";
        # Leave Ctrl+Shift+←/→ to the shell (select by word).
        "kitty_mod+left" = "no_op";
        "kitty_mod+right" = "no_op";

        # Scrollback in bat, with line numbers.
        "f1" =
          "launch --stdin-source=@screen_scrollback --stdin-add-formatting bat --color=always --style=numbers";
      }
      // lib.listToAttrs (
        map (n: lib.nameValuePair "alt+${toString n}" "goto_tab ${toString n}") (lib.range 1 9)
      );
    };

    xdg.configFile = {
      "kitty/open-actions.conf".source = ./open-actions.conf;
      "kitty/shaders/dim-inactive-lighter.pipeline".source = ./dim-inactive-lighter.pipeline;
      # Default terminal for xdg-terminal-exec (used by GNOME and others).
      "xdg-terminals.list".text = "kitty.desktop\n";
    };

    # "Open in kitty" in Nautilus' context menu (needs python3-nautilus / nautilus-python).
    xdg.dataFile."nautilus-python/extensions/open-in-kitty.py".source = ./open-in-kitty.py;
  };
}
