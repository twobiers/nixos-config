# GNOME preferences via dconf. Home Manager re-applies these on every switch,
# so changing them in GNOME's UI only lasts until the next switch.
{ config, lib, ... }:
let
  cfg = config.my.desktop.gnome;
in
{
  options.my.desktop.gnome = {
    enable = lib.mkEnableOption "GNOME preferences";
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
  };

  config = lib.mkIf cfg.enable {
    dconf.settings = {
      "org/gnome/desktop/peripherals/touchpad".natural-scroll = true;
      "org/gnome/shell".favorite-apps = cfg.favoriteApps;
    };
  };
}
