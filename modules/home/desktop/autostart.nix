# Apps started on login: one ~/.config/autostart/<name>.desktop each.
{ config, lib, ... }:
let
  cfg = config.my.desktop.autostart;
in
{
  options.my.desktop.autostart = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    example = {
      spotify = "spotify";
      firefox-work = "firefox -P Work --new-instance";
    };
    description = "Name -> command to run on login.";
  };

  config = lib.mkIf (cfg != { }) {
    xdg.configFile = lib.mapAttrs' (
      name: exec:
      lib.nameValuePair "autostart/${name}.desktop" {
        text = ''
          [Desktop Entry]
          Type=Application
          Name=${name}
          Exec=${exec}
          Terminal=false
          NoDisplay=true
          X-GNOME-Autostart-enabled=true
        '';
      }
    ) cfg;
  };
}
