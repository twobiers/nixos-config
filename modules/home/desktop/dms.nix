# DMS (Dux Modular Shell), the shell of the niri session (niri.nix): plugins,
# the settings this repo cares about, and niri's portal preferences (Dux Files
# as file chooser).
#
# DMS keeps everything in ~/.config/dms/settings.json and changes it from its
# settings UI, so the file stays DMS's own. On every switch the keys in
# `settings` are merged in; anything else changed in the UI is kept.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.dms;
  json = pkgs.formats.json { };
  dmsDir = "${config.xdg.configHome}/dms";

  # mergeJson FILE PATCH: deep-merge PATCH into FILE (created if missing).
  mergeJson = pkgs.writeShellScript "dms-merge-json" ''
    set -eu
    mkdir -p "$(dirname "$1")"
    if [ -s "$1" ]; then
      ${lib.getExe pkgs.jq} -s '.[0] * .[1]' "$1" "$2" > "$1.tmp"
      mv "$1.tmp" "$1"
    else
      install -m 644 "$2" "$1"
    fi
  '';

  # dropPlugin DMS_DIR ID: forget a plugin DMS installed itself.
  dropPlugin = pkgs.writeShellScript "dms-drop-plugin" ''
    set -eu
    rm -f "$1/plugins/$2" "$1/plugins/$2.meta"
    if [ -f "$1/plugins.lock.json" ]; then
      ${lib.getExe pkgs.jq} --arg id "$2" 'del(.plugins[$id])' "$1/plugins.lock.json" > "$1/plugins.lock.json.tmp"
      mv "$1/plugins.lock.json.tmp" "$1/plugins.lock.json"
    fi
  '';
in
{
  options.my.desktop.dms = {
    enable = lib.mkEnableOption "DMS plugins and settings";

    settings = lib.mkOption {
      inherit (json) type;
      default = { };
      description = "Keys merged into ~/.config/dms/settings.json on every switch.";
    };

    plugins = lib.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      description = "Plugin id -> plugin directory, linked into ~/.config/dms/plugins and enabled.";
    };

    packages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Tools the plugins call (installed for the user).";
    };
  };

  config = lib.mkIf cfg.enable {
    my.desktop.dms = {
      settings = {
        # ISO dates in the bar clock and on the lock screen. Dates are the one
        # thing DMS doesn't take from the locale (its fallback is "ddd d").
        clockDateFormat = "yyyy-MM-dd";
        lockDateFormat = "yyyy-MM-dd";
        # 24 h clock and weeks starting on Monday, set here rather than taken
        # from the locale: only NixOS hosts have LC_TIME=de_DE, Ubuntu runs
        # plain en_US. 1 = Monday (0 = Sunday, -1 = from the locale).
        clockFormat = "24h";
        firstDayOfWeek = 1;
        # Weather for where the machine is (GeoClue, else by IP).
        useAutoLocation = true;
        # The color theme (currentThemeName) is set per context in
        # profiles/{personal,work}/home.nix.
        currentThemeCategory = "generic";
        # All of DMS's animations, in ms (popouts and modals follow it while
        # "sync component speeds" is on, the default).
        animationDuration = 100;
        # Lock the screen before every suspend (lid, power key, systemctl):
        # DMS holds a logind sleep delay until its lock is up. Off by default.
        lockBeforeSuspend = true;
      };

      # Screenshot annotation and screen recording; bound to Print in niri.nix.
      # The tools it lists as requirements follow (pkill is part of the base
      # system everywhere).
      #
      # Patched to copy screenshots as image/png only. Upstream copies through
      # DMS's clipboard.copyFile, which also offers the file as a document
      # portal URI (text/uri-list, x-special/gnome-copied-files). Apps that
      # prefer the file (Electron, e.g. Discord) then upload an empty file:
      # snaps can't see the host's portal entry, and the plugin deletes the
      # temp file 10 s after copying anyway.
      plugins.quickCapture = pkgs.runCommand "dms-plugin-quickCapture" { } ''
        cp -r ${inputs.dms-plugins}/quickCapture $out
        chmod -R u+w $out
        # The upstream function stays, renamed and unused.
        substituteInPlace $out/components/core/QuickCaptureActions.qml \
          --replace-fail 'function copyFileToClipboard(tempOut, callback) {' \
            'function copyFileToClipboard(tempOut, callback) {
                Proc.runCommand("quickCapture.copyPng", ["sh", "-c", "${lib.getExe' pkgs.wl-clipboard "wl-copy"} --type image/png < \"$1\" >/dev/null 2>&1", "_", tempOut], (out, code) => callback(code === 0 ? "" : (out || "wl-copy failed"), code));
            }

            function copyFileToClipboardViaDms(tempOut, callback) {'
      '';
      packages = with pkgs; [
        ffmpeg # video thumbnails
        imagemagick # WebP/JPEG export, OCR/QR crop
        img2pdf # PDF export
        # OCR, English and German only (all languages are several hundred MB).
        (tesseract.override {
          enableLanguages = [
            "eng"
            "deu"
          ];
        })
        # Recording: NixOS adds gpu-screen-recorder (modules/nixos/desktop.nix),
        # which needs a privileged helper. Without it, as on Ubuntu, the
        # plugin falls back to wf-recorder (no audio, no pause).
        wf-recorder
        zbar # QR codes
      ];
    };

    home.packages = cfg.packages;

    # DMS has no launcher entry for its settings (only IPC), so vicinae and
    # other launchers can't find them. `dms` comes from the system.
    xdg.desktopEntries.dms-settings = {
      name = "DMS Settings";
      genericName = "Desktop Shell Settings";
      comment = "Settings of the Dux Modular Shell";
      exec = "dms ipc call settings open";
      icon = "dev.duxlabs.shell";
      terminal = false;
      categories = [
        "Settings"
        "DesktopSettings"
      ];
      settings.Keywords = "dms;shell;bar;theme;wallpaper;settings;preferences;";
    };

    xdg.configFile =
      lib.mapAttrs' (id: src: lib.nameValuePair "dms/plugins/${id}" { source = src; }) cfg.plugins
      // {
        # niri's portal preferences (from its niri-portals.conf; GNOME has its
        # own), with Dux Files as the file chooser. Dux Files itself comes from the
        # system: programs.dux-files on NixOS, the PPA on Ubuntu.
        "xdg-desktop-portal/niri-portals.conf".text = lib.generators.toINI { } {
          preferred = {
            default = "gnome;gtk;";
            "org.freedesktop.impl.portal.Access" = "gtk;";
            "org.freedesktop.impl.portal.FileChooser" = "dfiles;gtk;";
            "org.freedesktop.impl.portal.Notification" = "gtk;";
            "org.freedesktop.impl.portal.Secret" = "oo7-portal;gnome-keyring;";
          };
        };

        # Dux Files as the default file manager in niri. Otherwise kitty's
        # kitty-open.desktop, which claims inode/directory, wins, and
        # `xdg-open DIR` (Quick Capture's "Open Folder", ...) opens a terminal.
        # A desktop-specific list (read before mimeapps.list by xdg-mime and
        # GLib while XDG_CURRENT_DESKTOP=niri), so GNOME keeps Nautilus and
        # mimeapps.list stays writable for apps.
        "niri-mimeapps.list".text = lib.generators.toINI { } {
          "Default Applications" = {
            "inode/directory" = "dev.duxlabs.files.desktop";
            "x-scheme-handler/trash" = "dev.duxlabs.files.desktop";
          };
        };
      };

    home.activation = {
      # Plugins installed through DMS (`dms plugins install`) are symlinks into
      # its git cache; replace those with the ones declared here instead of
      # moving them aside, as a backup next to them would load twice.
      dmsDropUnmanagedPlugins = lib.hm.dag.entryBefore [ "checkLinkTargets" ] (
        lib.concatMapStrings (id: ''
          p=${lib.escapeShellArg "${dmsDir}/plugins/${id}"}
          if [ -L "$p" ] && [[ "$(readlink "$p")" != /nix/store/* ]]; then
            run ${dropPlugin} ${lib.escapeShellArg dmsDir} ${lib.escapeShellArg id}
          fi
        '') (lib.attrNames cfg.plugins)
      );

      dmsSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${mergeJson} ${lib.escapeShellArg "${dmsDir}/settings.json"} ${json.generate "dms-settings.json" cfg.settings}
        run ${mergeJson} ${lib.escapeShellArg "${dmsDir}/plugin_settings.json"} ${
          json.generate "dms-plugin-settings.json" (lib.mapAttrs (_: _: { enabled = true; }) cfg.plugins)
        }
      '';
    };
  };
}
