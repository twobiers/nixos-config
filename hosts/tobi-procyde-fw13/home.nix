# Work laptop, Home Manager as a NixOS module.
{ ... }:
{
  my = {
    shell.enable = true;
    git.enable = true;
  };

  home.stateVersion = "26.05"; # Set once at install time; do not bump.
}
