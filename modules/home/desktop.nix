# Graphical user environment: fonts, terminal, GUI apps.
# On non-NixOS hosts this needs the GPU driver setup (see README). Enabled by the
# desktop/laptop profiles; headless hosts leave it off.
{ config, lib, ... }:
let
  cfg = config.my.desktop;
in
{
  options.my.desktop.enable = lib.mkEnableOption "graphical user environment";

  config = lib.mkIf cfg.enable {
    my.fonts.enable = lib.mkDefault true;
    my.kitty.enable = lib.mkDefault true;
  };
}
