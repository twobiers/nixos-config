# Graphical user environment: fonts, terminal, GUI apps.
# On non-NixOS hosts this needs the GPU driver setup (see README). Enabled by the
# desktop/laptop profiles; headless hosts leave it off.
{ config, lib, ... }:
let
  cfg = config.my.desktop;

  electronWayland = {
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    NIXOS_OZONE_WL = "1";
  };
in
{
  imports = [
    ./gnome.nix
    ./niri.nix
    ./dms.nix
    ./apps.nix
    ./audio
    ./autostart.nix
    ./brave.nix
  ];

  options.my.desktop.enable = lib.mkEnableOption "graphical user environment";

  config = lib.mkIf cfg.enable {
    my.fonts.enable = lib.mkDefault true;
    my.kitty.enable = lib.mkDefault true;
    my.desktop.gnome.enable = lib.mkDefault true;
    my.desktop.niri.enable = lib.mkDefault true;
    my.desktop.audio.enable = lib.mkDefault true;
    my.desktop.apps.enable = lib.mkDefault true;
    my.vscode.enable = lib.mkDefault true;

    # Native Wayland for Electron apps instead of XWayland (under X11 they
    # can't raise their own window in niri, e.g. from a tray click).
    # ELECTRON_OZONE_PLATFORM_HINT covers Electron apps from anywhere ("auto":
    # Wayland only when the session has one, so GNOME on Xorg is unaffected);
    # NIXOS_OZONE_WL makes Nix's Electron wrappers add the flags (on NixOS
    # also set system-wide, modules/nixos/desktop.nix). An explicit
    # --ozone-platform flag still wins (the Discord snap passes x11; Discord
    # comes from nixpkgs on NixOS and the official .deb on Ubuntu, apps.nix).
    home.sessionVariables = electronWayland;
    # Apps started from the desktop, not a shell (environment.d).
    systemd.user.sessionVariables = electronWayland;
  };
}
