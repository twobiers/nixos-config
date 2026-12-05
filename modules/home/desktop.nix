# Graphical user environment: fonts, terminal, GUI apps. Enabled by the
# desktop/laptop profiles; headless hosts leave it off.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop;
in
{
  options.my.desktop.enable = lib.mkEnableOption "graphical user environment";

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;

    home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

    programs.ghostty = {
      enable = true;
      settings = {
        font-family = "JetBrainsMono Nerd Font";
        font-size = 11;
      };
    };
  };
}
