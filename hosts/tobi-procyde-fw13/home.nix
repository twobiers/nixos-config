# Work laptop, Home Manager as a NixOS module.
{ pkgs, ... }:
{
  my = {
    # The laptop screen in niri; the monitor setups (home; profiles/*/home.nix)
    # and the office widescreen are placed around it.
    desktop.niri.panel = {
      # Must be a mode the panel really has: niri falls back to the preferred
      # one otherwise, and the setup centering then assumes a wrong width
      # (laptop no longer centered below the BenQ, pokes out under the LG).
      mode = "2880x1920";
      scale = 1.5;
    };

    opencode.memoryMax = "16G";

    packages.extra = with pkgs; [
      element-desktop
      libreoffice
      signal-desktop
      spotify
      xournalpp
    ];

    desktop.autostart = {
      firefox = "firefox";
      spotify = "spotify";
    };

    desktop.gnome = {
      favoriteApps = [
        "firefox.desktop"
        "org.gnome.Nautilus.desktop"
        "kitty.desktop"
        "spotify.desktop"
        "1password.desktop"
        "code.desktop"
        "element-desktop.desktop"
        "workadventure.desktop"
      ];
      # Hides unused outputs/inputs from GNOME's quick settings.
      extraExtensions = [ pkgs.gnomeExtensions.quick-settings-audio-devices-hider ];
    };

    desktop.audio = {
      devices = {
        # Realtek ALC285 (card alsa_card.pci-0000_c1_00.6).
        internal-mic = {
          input = "alsa_input.pci-0000_c1_00.6.*";
          noiseSuppression = {
            enable = true;
            description = "Noise Suppressed Internal Mic";
            target = "alsa_input.pci-0000_c1_00.6.HiFi__Mic2__source";
          };
        };
        c920.noiseSuppression = {
          enable = true;
          target = "alsa_input.usb-046d_HD_Pro_Webcam_C920-02.analog-stereo";
        };
      };

      # Docked: Jabra, else the FiiO; mic: Jabra, else webcam, else built-in.
      priority = {
        outputs = [
          "jabra"
          "fiio-k5-pro"
        ];
        inputs = [
          "jabra"
          "c920"
          "internal-mic"
        ];
      };

      # The HDMI outputs of the dock and an unused USB sound card.
      hiddenNodes = [
        "alsa_input.usb-C-Media_Electronics_Inc._USB_Audio_Device-00.mono-fallback"
        "alsa_output.pci-0000_c1_00.1.HiFi__HDMI1__sink"
        "alsa_output.pci-0000_c1_00.1.HiFi__HDMI2__sink"
        "alsa_output.pci-0000_c1_00.1.HiFi__HDMI3__sink"
        "alsa_output.pci-0000_c1_00.1.HiFi__HDMI4__sink"
      ];

      # The auto-picked profile (Headset, Mic1, Speaker) records from the
      # headset jack, so the internal mic captures silence. Use Mic2.
      # device.profile only applies while WirePlumber has no saved profile for
      # the card; the priority rule also wins when it picks one later.
      wireplumber.extraConfig."99-internal-mic-profile" = {
        "monitor.alsa.rules" = [
          {
            matches = [ { "device.name" = "alsa_card.pci-0000_c1_00.6"; } ];
            actions.update-props."device.profile" = "HiFi (Mic1, Mic2, Speaker)";
          }
        ];
        "device.profile.priority.rules" = [
          {
            matches = [ { "device.name" = "alsa_card.pci-0000_c1_00.6"; } ];
            actions.update-props.priorities = [ "HiFi (Mic1, Mic2, Speaker)" ];
          }
        ];
      };
    };
  };

  home.stateVersion = "26.05"; # Set once at install time; do not bump.
}
