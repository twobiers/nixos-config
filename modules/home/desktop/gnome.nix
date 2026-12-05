# GNOME preferences and shell extensions. Home Manager re-applies these on
# every switch, so changes made in GNOME's UI only last until the next switch;
# change them here instead. Window sizes, history and similar state stay
# unmanaged, as do the keys Tiling Shell overrides itself (edge tiling, the
# maximize/tile keybindings): it restores them when disabled.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.gnome;
  inherit (lib.hm.gvariant)
    mkEmptyArray
    mkTuple
    mkUint32
    type
    ;

  extensionDir = p: "${p}/share/gnome-shell/extensions/${p.extensionUuid}";
in
{
  options.my.desktop.gnome = {
    enable = lib.mkEnableOption "GNOME preferences and extensions";

    favoriteApps = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      # Desktop-file ids; entries for apps that aren't installed are skipped by GNOME.
      default = [
        "firefox_firefox.desktop" # Ubuntu's snap
        "firefox.desktop"
        "code.desktop"
        "kitty.desktop"
        "org.gnome.Nautilus.desktop"
      ];
      description = "Apps pinned to the dash, in order.";
    };

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = with pkgs.gnomeExtensions; [
        advanced-alttab-window-switcher
        pip-on-top
        space-bar
        steal-my-focus-window
        tiling-shell
        vicinae
        window-calls
      ];
      description = "Extensions installed from nixpkgs and enabled.";
    };

    extraEnabledExtensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      # deckd@tobi is linked in from its own repo (~/Repos/privat/deckd).
      default = [
        "ding@rastersoft.com"
        "ubuntu-dock@ubuntu.com"
        "deckd@tobi"
      ];
      description = "UUIDs of extensions installed some other way (distro, by hand) to enable.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Linked into the per-user extension directory, which GNOME Shell always
    # scans; on non-NixOS hosts it doesn't necessarily see ~/.nix-profile.
    home.file = lib.listToAttrs (
      map (
        p:
        lib.nameValuePair ".local/share/gnome-shell/extensions/${p.extensionUuid}" {
          source = extensionDir p;
        }
      ) cfg.extensions
    );

    dconf.settings = {
      "org/gnome/shell" = {
        favorite-apps = cfg.favoriteApps;
        disable-user-extensions = false;
        enabled-extensions = map (p: p.extensionUuid) cfg.extensions ++ cfg.extraEnabledExtensions;
        disabled-extensions = [ "tiling-assistant@ubuntu.com" ]; # Ubuntu's, replaced by Tiling Shell
      };

      # Appearance
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        accent-color = "orange";
        gtk-theme = "Yaru-dark";
        icon-theme = "Yaru-dark";
        gtk-enable-primary-paste = true;
      };

      # Input
      "org/gnome/desktop/input-sources".sources = [
        (mkTuple [
          "xkb"
          "de+nodeadkeys"
        ])
      ];
      "org/gnome/desktop/peripherals/touchpad".natural-scroll = true;

      # Keyboard shortcuts. Super+Space opens vicinae, so input-source
      # switching is unbound.
      "org/gnome/desktop/wm/keybindings" = {
        switch-windows = [ "<Alt>Tab" ];
        switch-windows-backward = [ "<Shift><Alt>Tab" ];
        switch-input-source = mkEmptyArray type.string;
        switch-input-source-backward = mkEmptyArray type.string;
      };
      "org/gnome/shell/window-switcher".current-workspace-only = true;
      "org/gnome/shell/keybindings".show-screenshot-ui = [ "<Shift><Super>s" ];
      "org/gnome/settings-daemon/plugins/media-keys" = {
        mic-mute = [ "Calculator" ];
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae/"
        ];
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae" =
        lib.mkIf config.programs.vicinae.enable
          {
            name = "vicinae";
            binding = "<Super>space";
            # Absolute path: gnome-settings-daemon's PATH may not include the Nix profile.
            command = "${lib.getExe' config.programs.vicinae.package "vicinae"} toggle";
          };

      # Power and privacy
      "org/gnome/desktop/session".idle-delay = mkUint32 0; # never blank the screen
      "org/gnome/settings-daemon/plugins/power" = {
        sleep-inactive-ac-type = "suspend";
        sleep-inactive-ac-timeout = 7200;
      };
      "org/gnome/settings-daemon/plugins/color".night-light-schedule-automatic = false;
      "org/gnome/desktop/privacy".report-technical-problems = false;

      # Apps
      "org/gnome/desktop/sound".event-sounds = true;
      "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";

      # Extensions
      "org/gnome/shell/extensions/dash-to-dock" = {
        dock-position = "BOTTOM";
        dock-fixed = false;
        dash-max-icon-size = 48;
        background-opacity = 0.8;
        height-fraction = 0.9;
        multi-monitor = true;
        preferred-monitor = -2; # by connector, below
        preferred-monitor-by-connector = "DP-2";
        show-mounts = false;
        show-mounts-only-mounted = false;
      };

      "org/gnome/shell/extensions/tilingshell" = {
        # Two-column 50/50, full screen, and 33/67 and 67/33 splits.
        layouts-json = builtins.toJSON [
          {
            id = "1026625599";
            tiles = [
              {
                x = 0;
                y = 0;
                width = 0.5;
                height = 1;
                groups = [ 1 ];
              }
              {
                x = 0.5;
                y = 0;
                width = 0.5;
                height = 1;
                groups = [ 1 ];
              }
            ];
          }
          {
            id = "1026578978";
            tiles = [
              {
                x = 0;
                y = 0;
                width = 1;
                height = 1;
                groups = [ ];
              }
            ];
          }
          {
            id = "Layout 3";
            tiles = [
              {
                x = 0;
                y = 0;
                width = 0.33;
                height = 1;
                groups = [ 1 ];
              }
              {
                x = 0.33;
                y = 0;
                width = 0.67;
                height = 1;
                groups = [ 1 ];
              }
            ];
          }
          {
            id = "Layout 4";
            tiles = [
              {
                x = 0;
                y = 0;
                width = 0.67;
                height = 1;
                groups = [ 1 ];
              }
              {
                x = 0.67;
                y = 0;
                width = 0.33;
                height = 1;
                groups = [ 1 ];
              }
            ];
          }
        ];
        # One entry per monitor: [layout id, ...] pairs as the extension stores them.
        selected-layouts = [
          [
            "Layout 3"
            "1026625599"
          ]
          [
            "Layout 3"
            "1026625599"
          ]
        ];
        inner-gaps = mkUint32 0;
        outer-gaps = mkUint32 0;
        enable-window-border = false;
        window-use-custom-border-color = false;
        active-screen-edges = true;
        edge-tiling-mode = "default";
        top-edge-maximize = true;
        quarter-tiling-threshold = mkUint32 40;
        snap-assistant-threshold = 53;
        override-alt-tab = false;
      };

      "org/gnome/shell/extensions/advanced-alt-tab-window-switcher" = {
        win-switcher-popup-filter = 2; # current workspace
        app-switcher-popup-search-pref-running = false;
      };
    };
  };
}
