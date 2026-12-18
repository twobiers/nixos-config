# niri (scrolling tiling Wayland compositor) with DMS (Dux Modular Shell) as
# bar, notifications, lock screen, OSD, polkit agent and clipboard history
# (its plugins and settings: dms.nix).
# It is a second session next to GNOME: pick "Niri" on the login screen.
#
# niri and DMS themselves come from the system: NixOS's programs.niri and
# programs.dux-shell (modules/nixos/desktop.nix), the duxlabs PPA on Ubuntu
# (ubuntu/apt-packages.txt). This module writes ~/.config/niri/config.kdl.
#
# DMS's settings UI writes ~/.config/niri/dms/*.kdl (colors, layout, outputs,
# its own keybinds, ...). Those stay mutable and are included at the end, so
# what is set there wins over this file.
#
# Keybindings: niri matches a bind against the key's unshifted symbol on the
# active layout. The upstream defaults are written for US keyboards, and on
# German keys Slash, BracketLeft/Right and Equal sit behind Shift or AltGr, so
# those binds could never fire. They are moved to keys a German layout has
# unshifted; Mod+Shift+ß (that is, Mod+?) shows the overview of all binds.
#
# Tapping Super alone opens DMS's app search: needs niri newer than 26.04 (from git,
# see the niri input in flake.nix).
{
  config,
  host,
  lib,
  ...
}:
let
  cfg = config.my.desktop.niri;

  # Absolute paths: on Ubuntu the session's PATH may not include the Nix profile.
  terminal = lib.getExe config.programs.kitty.package;

  # Files DMS writes. `optional`: they only exist once DMS has run.
  dmsIncludes = [
    "colors"
    "layout"
    "alttab"
    "input"
    "cursor"
    "outputs"
    "windowrules"
    "wpblur"
    "binds"
  ];

  # Monitors. Each setup (my.desktop.niri.setups) has its own layout; on a
  # laptop it is moved next to the panel (eDP-1, kept at 0,0) as the setup
  # says. niri applies an `output` block whenever that monitor is connected,
  # so all setups are in the config at once and need no switching (kanshi).

  # Logical size of a mode ("3840x2160" or "3840x2160@60") at a scale; what
  # positions are measured in.
  logicalSize =
    mode: scale:
    let
      wh = lib.splitString "x" (lib.head (lib.splitString "@" mode));
      px = i: lib.toInt (lib.elemAt wh i);
      logical = n: builtins.floor (n / scale + 0.5);
    in
    {
      w = logical (px 0);
      h = logical (px 1);
    };

  panel = if cfg.panel == null then null else logicalSize cfg.panel.mode cfg.panel.scale;

  # Offset of a setup: its monitors' own positions start at 0,0. The panel is
  # placed against the box of `laptopAnchor`, or of the whole setup.
  setupOffset =
    setup:
    let
      boxOf =
        m:
        let
          s = logicalSize m.mode m.scale;
        in
        {
          left = m.position.x;
          top = m.position.y;
          right = m.position.x + s.w;
          bottom = m.position.y + s.h;
        };
      boxes = lib.mapAttrsToList (_: boxOf) setup.monitors;
      box =
        if setup.laptopAnchor != null then
          boxOf setup.monitors.${setup.laptopAnchor}
        else
          {
            left = 0;
            top = 0;
            right = lib.foldl' lib.max 0 (map (b: b.right) boxes);
            bottom = lib.foldl' lib.max 0 (map (b: b.bottom) boxes);
          };
      centerX = panel.w / 2 - (box.left + box.right) / 2;
    in
    if panel == null then
      {
        x = 0;
        y = 0;
      }
    else
      {
        # The panel centered below/above the box, or beside it with the
        # bottom edges aligned.
        below = {
          x = centerX;
          y = -box.bottom;
        };
        above = {
          x = centerX;
          y = panel.h - box.top;
        };
        left = {
          x = panel.w - box.left;
          y = panel.h - box.bottom;
        };
        right = {
          x = -box.right;
          y = panel.h - box.bottom;
        };
      }
      .${setup.laptop};

  setupOutputs = lib.concatMapAttrs (
    _: setup:
    let
      offset = setupOffset setup;
    in
    lib.mapAttrs (_: m: {
      inherit (m) mode scale;
      position = {
        x = m.position.x + offset.x;
        y = m.position.y + offset.y;
      };
    }) setup.monitors
  ) cfg.setups;

  # my.desktop.niri.outputs as KDL `output` blocks.
  outputsKdl = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: o:
      lib.concatStringsSep "\n" (
        [ "output ${builtins.toJSON name} {" ]
        ++ lib.optional (o.mode != null) "    mode ${builtins.toJSON o.mode}"
        ++ lib.optional (o.scale != null) "    scale ${toString o.scale}"
        ++ lib.optional (
          o.position != null
        ) "    position x=${toString o.position.x} y=${toString o.position.y}"
        ++ [ "}" ]
      )
    ) cfg.outputs
  );

  position = lib.types.submodule {
    options = {
      x = lib.mkOption {
        type = lib.types.int;
        default = 0;
      };
      y = lib.mkOption {
        type = lib.types.int;
        default = 0;
      };
    };
  };

  # Mod+3..9 focus a workspace by position, Mod+Ctrl+3..9 move the column
  # there. 1 and 2 are the named workspaces (binds below).
  workspaceBinds = lib.concatMapStringsSep "\n    " (
    n: "Mod+${n} { focus-workspace ${n}; }\n    Mod+Ctrl+${n} { move-column-to-workspace ${n}; }"
  ) (map toString (lib.range 3 9));
in
{
  options.my.desktop.niri = {
    enable = lib.mkEnableOption "the niri session with DMS";

    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "KDL appended before DMS's includes (for hosts).";
    };

    setups = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            laptop = lib.mkOption {
              type = lib.types.enum [
                "below"
                "above"
                "left"
                "right"
              ];
              default = "below";
              description = ''
                Where a laptop's screen sits next to this setup: centered
                below or above it, or left or right of it with the bottom
                edges aligned. Only matters on hosts with `panel` set.
              '';
            };
            laptopAnchor = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = ''
                The monitor (a key of `monitors`) the laptop's screen is
                placed against; null: the whole setup.
              '';
            };
            monitors = lib.mkOption {
              type = lib.types.attrsOf (
                lib.types.submodule {
                  options = {
                    mode = lib.mkOption {
                      type = lib.types.str;
                      example = "3840x2160@60";
                      description = "Resolution (and refresh rate); needed to place the setup.";
                    };
                    scale = lib.mkOption {
                      type = lib.types.number;
                      default = 1;
                    };
                    position = lib.mkOption {
                      type = position;
                      default = { };
                      description = "Top-left corner within the setup, in logical pixels (mode / scale).";
                    };
                  };
                }
              );
              description = ''
                Monitors by "make model serial" as `niri msg outputs` shows
                them (stays the same on any port or dock).
              '';
            };
          };
        }
      );
      default = { };
      description = "Monitor setups (desk, office, ...). Defined in the profiles.";
    };

    panel = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.submodule {
          options = {
            mode = lib.mkOption {
              type = lib.types.str;
              example = "2256x1504";
              description = "The panel's resolution.";
            };
            scale = lib.mkOption {
              type = lib.types.number;
              default = 1;
            };
          };
        }
      );
      default = null;
      description = "A laptop's own screen (eDP-1). Setups are placed around it.";
    };

    outputs = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            mode = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              example = "3840x2160@60";
              description = "Resolution and refresh rate; null: the monitor's preferred one.";
            };
            scale = lib.mkOption {
              type = lib.types.nullOr lib.types.number;
              default = null;
              description = "Scale factor; null: niri guesses from the monitor's size.";
            };
            position = lib.mkOption {
              type = lib.types.nullOr position;
              default = null;
              description = ''
                Top-left corner in logical pixels (mode divided by scale);
                may be negative. null: niri places it right of the others.
              '';
            };
          };
        }
      );
      default = { };
      description = ''
        The `output` blocks written to niri's config, from `setups` and
        `panel`. Set directly only for monitors outside any setup; by
        connector (eDP-1) or by "make model serial".
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    my.desktop.dms.enable = lib.mkDefault true;

    # The laptop panel at 0,0 and leftmost: niri places monitors without a
    # position to the right of the rightmost one (top edges aligned), the
    # panel first only when it has one.
    my.desktop.niri.outputs = lib.mkMerge [
      setupOutputs
      (lib.mkIf (host.formFactor == "laptop") {
        "eDP-1" = {
          position = lib.mkDefault {
            x = 0;
            y = 0;
          };
          mode = lib.mkIf (cfg.panel != null) cfg.panel.mode;
          scale = lib.mkIf (cfg.panel != null) cfg.panel.scale;
        };
      })
    ];

    xdg.configFile."niri/config.kdl".text = ''
      // Managed by Home Manager (modules/home/desktop/niri.nix): edit it there.
      // Settings changed in DMS's UI land in dms/*.kdl, included at the end.

      input {
          keyboard {
              xkb {
                  layout "de"
                  variant "nodeadkeys"
              }
          }
          touchpad {
              tap
              natural-scroll
              dwt
          }
      }

      screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

      // DMS shows its own cheatsheet; niri's would pop up at every login.
      hotkey-overlay {
          skip-at-startup
      }

      // Named workspaces for the apps that are always open: they always exist,
      // sit at the top of the monitor (so they are Mod+1 and Mod+2 there, the
      // others start at 3) and their apps open on them (window rules below).
      workspace "chat"
      workspace "music"

      // All animations at half their default duration: snappy, still visible.
      // Lower is faster; `off` inside this block disables them.
      animations {
          slowdown 0.5
      }

      layout {
          center-focused-column "never"
          preset-column-widths {
              proportion 0.33333
              proportion 0.5
              proportion 0.66667
          }
          default-column-width { proportion 0.5; }
      }

      window-rule {
          match app-id=r#"firefox$"# title="^Picture-in-Picture$"
          open-floating true
      }

      // Pin apps to monitors; the rule is skipped while the monitor is
      // disconnected. The BenQ name matches the home setup in profiles/common/home.nix.
      window-rule {
          match app-id=r#"firefox$"#
          open-on-output "PNP(BNQ) BenQ PD2700U ETN4P00736SL0"
      }

      window-rule {
          match app-id=r#"^brave-office\.procyde\.online__"#
          open-on-output "eDP-1"
      }

      // Blank scaffolding for the everyday apps; properties as needed.
      window-rule {
          match app-id=r#"^kitty$"#
      }

      window-rule {
          match app-id=r#"^code$"#
      }

      window-rule {
          match app-id=r#"^Spotify$"#
          open-on-workspace "music"
      }

      window-rule {
          match app-id=r#"^discord$"#
          open-on-workspace "chat"
      }

      binds {
          // Overview of all binds: Mod+? (? is Shift+ß on German keys).
          Mod+Shift+ssharp { show-hotkey-overlay; }

          // Apps
          Mod+T hotkey-overlay-title="Terminal: kitty" { spawn "${terminal}"; }
          Mod+Return hotkey-overlay-title=null { spawn "${terminal}"; }
          Mod+D hotkey-overlay-title=null { spawn "dms" "ipc" "call" "spotlight" "toggle"; }
          // Super alone. On release, and only when no other key or click came
          // in between, so Super+... binds are unaffected. Not passed on to
          // the focused app.
          Mod pass-through=false hotkey-overlay-title=null {
              release { spawn "dms" "ipc" "call" "spotlight" "toggle"; }
          }

          // DMS
          Mod+Space hotkey-overlay-title="DMS: app search" { spawn "dms" "ipc" "call" "spotlight" "toggle"; }
          Mod+V hotkey-overlay-title="DMS: clipboard history" { spawn "dms" "ipc" "call" "clipboard" "toggle"; }
          Mod+N hotkey-overlay-title="DMS: notifications" { spawn "dms" "ipc" "call" "notifications" "toggle"; }
          Mod+Comma hotkey-overlay-title="DMS: settings" { spawn "dms" "ipc" "call" "settings" "focusOrToggle"; }
          Mod+X hotkey-overlay-title="DMS: power menu" { spawn "dms" "ipc" "call" "powermenu" "toggle"; }
          Super+Alt+L hotkey-overlay-title="Lock the screen" { spawn "dms" "ipc" "call" "lock" "lock"; }
          Ctrl+Alt+Delete hotkey-overlay-title="DMS: processes" { spawn "dms" "ipc" "call" "processlist" "focusOrToggle"; }
          Super+Alt+S allow-when-locked=true hotkey-overlay-title=null { spawn-sh "pkill orca || exec orca"; }

          // Media keys, through DMS for its on-screen display. The Calculator
          // key mutes the mic, as on GNOME.
          XF86AudioRaiseVolume allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "increment" "3"; }
          XF86AudioLowerVolume allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "decrement" "3"; }
          XF86AudioMute        allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "mute"; }
          XF86AudioMicMute     allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "micmute"; }
          XF86Calculator       allow-when-locked=true { spawn "dms" "ipc" "call" "audio" "micmute"; }
          XF86AudioPlay        allow-when-locked=true { spawn "dms" "ipc" "call" "mpris" "playPause"; }
          XF86AudioStop        allow-when-locked=true { spawn "dms" "ipc" "call" "mpris" "stop"; }
          XF86AudioPrev        allow-when-locked=true { spawn "dms" "ipc" "call" "mpris" "previous"; }
          XF86AudioNext        allow-when-locked=true { spawn "dms" "ipc" "call" "mpris" "next"; }
          XF86MonBrightnessUp   allow-when-locked=true { spawn "dms" "ipc" "call" "brightness" "increment" "5" ""; }
          XF86MonBrightnessDown allow-when-locked=true { spawn "dms" "ipc" "call" "brightness" "decrement" "5" ""; }

          // Windows
          Mod+Q repeat=false { close-window; }
          Alt+F4 repeat=false hotkey-overlay-title=null { close-window; }
          Mod+O repeat=false { toggle-overview; }

          Mod+Left  { focus-column-left; }
          Mod+Down  { focus-window-down; }
          Mod+Up    { focus-window-up; }
          Mod+Right { focus-column-right; }
          Mod+H     { focus-column-left; }
          Mod+J     { focus-window-down; }
          Mod+K     { focus-window-up; }
          Mod+L     { focus-column-right; }

          Mod+Ctrl+Left  { move-column-left; }
          Mod+Ctrl+Down  { move-window-down; }
          Mod+Ctrl+Up    { move-window-up; }
          Mod+Ctrl+Right { move-column-right; }
          Mod+Ctrl+H     { move-column-left; }
          Mod+Ctrl+J     { move-window-down; }
          Mod+Ctrl+K     { move-window-up; }
          Mod+Ctrl+L     { move-column-right; }

          Mod+Home      { focus-column-first; }
          Mod+End       { focus-column-last; }
          Mod+Ctrl+Home { move-column-to-first; }
          Mod+Ctrl+End  { move-column-to-last; }

          // Monitors
          Mod+Shift+Left  { focus-monitor-left; }
          Mod+Shift+Down  { focus-monitor-down; }
          Mod+Shift+Up    { focus-monitor-up; }
          Mod+Shift+Right { focus-monitor-right; }
          Mod+Shift+H     { focus-monitor-left; }
          Mod+Shift+J     { focus-monitor-down; }
          Mod+Shift+K     { focus-monitor-up; }
          Mod+Shift+L     { focus-monitor-right; }

          // Titled so they show in the overlay (the H/J/K/L twins are not).
          Mod+Shift+Ctrl+Left  hotkey-overlay-title="Move window to monitor left" { move-column-to-monitor-left; }
          Mod+Shift+Ctrl+Down  hotkey-overlay-title="Move window to monitor below" { move-column-to-monitor-down; }
          Mod+Shift+Ctrl+Up    hotkey-overlay-title="Move window to monitor above" { move-column-to-monitor-up; }
          Mod+Shift+Ctrl+Right hotkey-overlay-title="Move window to monitor right" { move-column-to-monitor-right; }
          Mod+Shift+Ctrl+H     { move-column-to-monitor-left; }
          Mod+Shift+Ctrl+J     { move-column-to-monitor-down; }
          Mod+Shift+Ctrl+K     { move-column-to-monitor-up; }
          Mod+Shift+Ctrl+L     { move-column-to-monitor-right; }

          // Workspaces
          Mod+Page_Down      { focus-workspace-down; }
          Mod+Page_Up        { focus-workspace-up; }
          Mod+U              { focus-workspace-down; }
          Mod+I              { focus-workspace-up; }
          Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
          Mod+Ctrl+Page_Up   { move-column-to-workspace-up; }
          Mod+Ctrl+U         { move-column-to-workspace-down; }
          Mod+Ctrl+I         { move-column-to-workspace-up; }
          Mod+Shift+Page_Down { move-workspace-down; }
          Mod+Shift+Page_Up   { move-workspace-up; }
          Mod+Shift+U         { move-workspace-down; }
          Mod+Shift+I         { move-workspace-up; }

          Mod+WheelScrollDown      cooldown-ms=150 { focus-workspace-down; }
          Mod+WheelScrollUp        cooldown-ms=150 { focus-workspace-up; }
          Mod+Ctrl+WheelScrollDown cooldown-ms=150 { move-column-to-workspace-down; }
          Mod+Ctrl+WheelScrollUp   cooldown-ms=150 { move-column-to-workspace-up; }
          Mod+WheelScrollRight      { focus-column-right; }
          Mod+WheelScrollLeft       { focus-column-left; }
          Mod+Ctrl+WheelScrollRight { move-column-right; }
          Mod+Ctrl+WheelScrollLeft  { move-column-left; }
          Mod+Shift+WheelScrollDown      { focus-column-right; }
          Mod+Shift+WheelScrollUp        { focus-column-left; }
          Mod+Ctrl+Shift+WheelScrollDown { move-column-right; }
          Mod+Ctrl+Shift+WheelScrollUp   { move-column-left; }

          Mod+1      hotkey-overlay-title="Workspace: chat" { focus-workspace "chat"; }
          Mod+2      hotkey-overlay-title="Workspace: music" { focus-workspace "music"; }
          Mod+Ctrl+1 hotkey-overlay-title="Move window to chat" { move-column-to-workspace "chat"; }
          Mod+Ctrl+2 hotkey-overlay-title="Move window to music" { move-column-to-workspace "music"; }
          ${workspaceBinds}

          // Columns. US Mod+[ / Mod+] become Mod+Ö / Mod+Ä (left, right).
          Mod+odiaeresis { consume-or-expel-window-left; }
          Mod+adiaeresis { consume-or-expel-window-right; }
          Mod+Period     { expel-window-from-column; }

          Mod+R            { switch-preset-column-width; }
          Mod+Shift+R      { switch-preset-column-width-back; }
          Mod+Ctrl+Shift+R { switch-preset-window-height; }
          Mod+Ctrl+R       { reset-window-height; }
          Mod+F            { maximize-column; }
          Mod+Shift+F      { fullscreen-window; }
          Mod+M            { maximize-window-to-edges; }
          Mod+Ctrl+F       { expand-column-to-available-width; }
          Mod+C            { center-column; }
          Mod+Ctrl+C       { center-visible-columns; }
          Mod+W            { toggle-column-tabbed-display; }

          // Size: Minus / Plus, the keys next to the period and next to Ü.
          // (US Mod+= is Shift+0 on German keys.)
          // Titled so they show in the overlay (also for floating windows,
          // e.g. Firefox's Picture-in-Picture; or Mod + right-drag).
          Mod+Minus       hotkey-overlay-title="Narrower window" { set-column-width "-10%"; }
          Mod+Plus        hotkey-overlay-title="Wider window" { set-column-width "+10%"; }
          Mod+Shift+Minus hotkey-overlay-title="Shorter window" { set-window-height "-10%"; }
          Mod+Shift+Plus  hotkey-overlay-title="Taller window" { set-window-height "+10%"; }

          // Floating (Mod+V is DMS's clipboard)
          Mod+Shift+V { toggle-window-floating; }
          Mod+Ctrl+V  { switch-focus-between-floating-and-tiling; }

          // Screenshots and recordings: DMS's Quick Capture plugin (dms.nix)
          // opens its editor. Mod+Shift+S as on GNOME.
          Print       hotkey-overlay-title="Screenshot: region" { spawn "dms" "ipc" "call" "quickCapture" "screenshot" "region" "edit"; }
          Mod+Shift+S hotkey-overlay-title=null { spawn "dms" "ipc" "call" "quickCapture" "screenshot" "region" "edit"; }
          Ctrl+Print  hotkey-overlay-title="Screenshot: screen" { spawn "dms" "ipc" "call" "quickCapture" "screenshot" "output" "edit"; }
          Alt+Print   hotkey-overlay-title="Screenshot: window" { spawn "dms" "ipc" "call" "quickCapture" "screenshot" "window" "edit"; }
          Mod+Print   hotkey-overlay-title="Quick Capture menu" { spawn "dms" "ipc" "call" "quickCapture" "toggle"; }
          Shift+Print hotkey-overlay-title="Record region (again: stop)" { spawn "dms" "ipc" "call" "quickCapture" "recordToggleMode" "region"; }
          // niri's own, no annotation
          Mod+Ctrl+Print { screenshot; }

          // Session
          Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }
          Mod+Shift+E { quit; }
          Mod+Shift+P { power-off-monitors; }
      }

      ${outputsKdl}

      ${cfg.extraConfig}

      // DMS Include Configs
      ${lib.concatMapStringsSep "\n" (f: ''include optional=true "dms/${f}.kdl"'') dmsIncludes}
    '';

    # The duxlabs PPA enables dms.service for every graphical session, GNOME's
    # included. Only start it in niri. (NixOS ties it to niri.service instead.)
    xdg.configFile."systemd/user/dms.service.d/niri-only.conf" = lib.mkIf (!host.nixos) {
      text = ''
        [Unit]
        ConditionEnvironment=XDG_CURRENT_DESKTOP=niri
      '';
    };
  };
}
