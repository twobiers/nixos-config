# Reusable NixOS modules, imported by every NixOS host.
{
  imports = [
    ./core.nix
    ./secrets.nix
    ./desktop.nix
    ./firefox.nix
    ./protonvpn.nix
    ./virtualisation.nix
    ./hardware
  ];
}
