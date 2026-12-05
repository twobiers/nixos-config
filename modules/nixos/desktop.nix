# Graphical system: display manager, desktop, audio. Enabled by the
# desktop/laptop profiles.
{ config, lib, ... }:
let
  cfg = config.my.desktop;
in
{
  options.my.desktop.enable = lib.mkEnableOption "graphical system";

  config = lib.mkIf cfg.enable {
    services = {
      displayManager.gdm.enable = true;
      desktopManager.gnome.enable = true;
      pipewire = {
        enable = true;
        pulse.enable = true;
      };
    };
    security.rtkit.enable = true;
  };
}
