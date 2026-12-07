# Graphical system: GNOME and niri (with DMS) behind Dux Greeter (or GDM),
# PipeWire, printing. Enabled by the
# desktop/laptop profiles. Per-device audio tweaks are user-level drop-ins
# (modules/home/desktop/audio), so they work on Ubuntu too.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop;
in
{
  options.my.desktop = {
    enable = lib.mkEnableOption "graphical system";
    niri.enable = lib.mkEnableOption "the niri session with DMS (Dux Modular Shell), next to GNOME" // {
      default = cfg.enable;
      defaultText = lib.literalExpression "config.my.desktop.enable";
    };
    greeter = lib.mkOption {
      type = lib.types.enum [
        "dux"
        "gdm"
      ];
      default = if cfg.niri.enable then "dux" else "gdm";
      defaultText = lib.literalExpression ''if config.my.desktop.niri.enable then "dux" else "gdm"'';
      description = ''
        Login screen: Dux Greeter (DMS's lock screen look, on greetd, runs in
        niri) or GDM. GNOME is a session in both.
      '';
    };
  };

  config = lib.mkMerge [
    { programs.vicinae.input-server.enable = lib.mkDefault cfg.enable; }
    # Its config.kdl comes from Home Manager (modules/home/desktop/niri.nix).
    # programs.niri also sets up the portals and gnome-keyring, and makes niri
    # the login screen's default session; GDM then remembers the last pick.
    (lib.mkIf cfg.niri.enable {
      programs.niri.enable = true;
      programs.dux-shell = {
        enable = true;
        # Not graphical-session.target: that is also reached in GNOME.
        systemd.target = "niri.service";
      };
      # Recording backend of DMS's Quick Capture plugin; this adds the
      # privileged helper it needs to capture whole screens.
      programs.gpu-screen-recorder.enable = true;
      # DMS's weather finds its location through GeoClue (GNOME enables it too).
      services.geoclue2.enable = true;

      # The Dux apps around DMS. Dux Files is the file chooser in niri
      # (modules/home/desktop/dms.nix); it also registers as the desktop's
      # file manager (org.freedesktop.FileManager1), as Nautilus does.
      programs.dux-files = {
        enable = true;
        portal.enable = true;
      };
      # File search for DMS's launcher, a user service in every session.
      programs.dux-search.enable = true;
      # CPU/GPU/process monitor CLI (DMS has its own built in).
      environment.systemPackages = [ pkgs.dux-gop ];
    })
    (lib.mkIf cfg.enable {
      services = {
        displayManager.gdm.enable = cfg.greeter == "gdm";
        # Its theme, wallpaper and lock screen widgets are copied from the
        # user's DMS files each time greetd starts.
        displayManager.dux-greeter = lib.mkIf (cfg.greeter == "dux") {
          enable = true;
          compositor.name = "niri";
          # Same keyboard as the console and X11 default (core.nix), so the
          # password isn't typed on a US layout. Touchpad mirrors the session
          # config (modules/home/desktop/niri.nix); niri defaults tap-to-click
          # to off, so without this taps do nothing in the greeter.
          compositor.customConfig = ''
            input {
                keyboard {
                    xkb {
                        layout "${config.services.xserver.xkb.layout}"
                        variant "${config.services.xserver.xkb.variant}"
                    }
                }
                touchpad {
                    tap
                    natural-scroll
                    dwt
                }
            }
          '';
          configHome = config.users.users.${host.user}.home;
        };
        desktopManager.gnome.enable = true;

        # Trim GNOME: no games, no software center, no online accounts.
        gnome = {
          games.enable = false;
          gnome-software.enable = false;
          gnome-online-accounts.enable = lib.mkForce false;
        };

        pulseaudio.enable = false;
        pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
        };

        printing.enable = true;
      };
      security.rtkit.enable = true;

      environment.gnome.excludePackages = with pkgs; [
        decibels
        epiphany
        gnome-maps
        gnome-music
        gnome-tour
        gnome-weather
        showtime
        simple-scan
        yelp
      ];

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      xdg.portal.enable = true;
      # Export $XDG_CACHE_HOME etc. explicitly: some apps only follow the XDG
      # base dir spec when the variables are actually set.
      xdg.directories.enable = true;

      # Native Wayland for Electron/Chromium apps.
      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      # vicinae itself is a user app (modules/home/desktop/apps.nix); this is its
      # input server for pasting, which needs a capability only root can grant.
      programs.vicinae.input-server.package = pkgs.vicinae;
      # It can read every /dev/input device (all keystrokes). Upstream makes the
      # wrapper executable for everyone; only the desktop user may run it here.
      users.groups.vicinae-input.members = [ host.user ];
      security.wrappers.vicinae-input-server = lib.mkIf config.programs.vicinae.input-server.enable {
        group = lib.mkForce "vicinae-input";
        permissions = lib.mkForce "u+rx,g+x";
      };
    })
  ];
}
