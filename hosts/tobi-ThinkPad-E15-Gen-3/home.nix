# ThinkPad E15 Gen 3 laptop (Ubuntu), Home Manager standalone.
#
# Nix is the default here; chezmoi only keeps what has not been migrated yet.
{ ... }:
{
  # The laptop screen in niri; monitor setups are placed around it.
  my.desktop.niri.panel = {
    mode = "1920x1080";
    scale = 1;
  };

  home.stateVersion = "26.11"; # Set once at install time; do not bump.
}
