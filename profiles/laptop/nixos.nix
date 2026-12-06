# A laptop is a desktop plus battery, wifi and bluetooth concerns.
{ lib, ... }:
{
  imports = [ ../desktop/nixos.nix ];

  services.power-profiles-daemon.enable = lib.mkDefault true;
  services.upower.enable = lib.mkDefault true;
  hardware.bluetooth.enable = lib.mkDefault true;
}
