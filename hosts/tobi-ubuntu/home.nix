# Ubuntu desktop, Home Manager standalone.
#
# Nix is the default here; chezmoi only keeps what has not been migrated yet.
{ ... }:
{
  # Home Manager on a non-NixOS distro (XDG data dirs, locale archive, ...).
  targets.genericLinux.enable = true;

  my = {
    shell.enable = true;
    git.enable = true;
    desktop.gnome.dockMonitor = "DP-2";
  };

  home.stateVersion = "26.11"; # Set once at install time; do not bump.
}
