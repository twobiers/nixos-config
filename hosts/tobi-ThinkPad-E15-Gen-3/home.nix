# ThinkPad E15 Gen 3 laptop (Ubuntu), Home Manager standalone.
#
# Nix is the default here; chezmoi only keeps what has not been migrated yet.
{ ... }:
{
  # Home Manager on a non-NixOS distro (XDG data dirs, locale archive, ...).
  targets.genericLinux.enable = true;

  my = {
    shell.enable = true;
    git.enable = true;
  };

  home.stateVersion = "26.11"; # Set once at install time; do not bump.
}
