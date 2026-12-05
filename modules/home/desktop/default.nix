# Graphical user environment: fonts, terminal, GUI apps.
# On non-NixOS hosts this needs the GPU driver setup (see README). Enabled by the
# desktop/laptop profiles; headless hosts leave it off.
{ config, lib, ... }:
let
  cfg = config.my.desktop;
in
{
  imports = [
    ./gnome.nix
    ./audio
  ];

  options.my.desktop.enable = lib.mkEnableOption "graphical user environment";

  config = lib.mkIf cfg.enable {
    my.fonts.enable = lib.mkDefault true;
    my.kitty.enable = lib.mkDefault true;
    my.desktop.gnome.enable = lib.mkDefault true;
    my.desktop.audio.enable = lib.mkDefault true;
    my.vscode.enable = lib.mkDefault true;

    # Shortcut cheat sheets for keyhint (binary installed outside Nix for now).
    xdg.configFile."keyhint/spotify.toml".source = ./keyhint-spotify.toml;
  };
}
