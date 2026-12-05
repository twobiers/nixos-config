# Ubuntu desktop, Home Manager standalone.
#
# Migration state: chezmoi still owns most dotfiles here. Turn on a `my.*`
# module only after removing the matching files from chezmoi (or adding them
# to .chezmoiignore), otherwise the two tools fight over the same files.
{ ... }:
{
  # Home Manager on a non-NixOS distro (XDG data dirs, locale archive, ...).
  targets.genericLinux.enable = true;

  my = {
    shell.enable = false;
    git.enable = false;
    desktop.enable = false;
  };

  home.stateVersion = "26.11"; # Set once at install time; do not bump.
}
