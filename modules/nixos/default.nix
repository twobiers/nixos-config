# Reusable NixOS modules, imported by every NixOS host.
{ inputs, ... }:
{
  imports = [
    ./core.nix
    ./secrets.nix
    ./desktop.nix
    ./firefox.nix
    ./hostenv.nix
    ./mutable-hosts.nix
    ./protonvpn.nix
    ./virtualisation.nix
    ./hardware
  ];
}
