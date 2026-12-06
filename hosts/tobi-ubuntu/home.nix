# Ubuntu desktop, Home Manager standalone.
#
# Nix is the default here; chezmoi only keeps what has not been migrated yet.
# niri's monitors: the "home" setup (profiles/common/home.nix).
{ ... }:
{
  my.desktop.gnome.dockMonitor = "DP-2";

  home.stateVersion = "26.11"; # Set once at install time; do not bump.
}
