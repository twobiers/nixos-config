# Graphical user environment: fonts, terminal, GUI apps. Enabled by the
# desktop/laptop profiles; headless hosts leave it off.
{ config, lib, ... }:
let
  cfg = config.my.desktop;
in
{
  options.my.desktop.enable = lib.mkEnableOption "graphical user environment";

  config = lib.mkIf cfg.enable {
    my.fonts.enable = lib.mkDefault true;

    programs.ghostty = {
      enable = true;
      settings = {
        font-family = "JetBrainsMono Nerd Font";
        font-size = 11;
      };
    };
  };
}
