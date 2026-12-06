# Reusable NixOS modules, imported by every NixOS host.
{ inputs, ... }:
{
  imports = [
    # programs.vicinae.input-server: capability wrapper for clipboard pasting.
    inputs.vicinae.nixosModules.default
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
