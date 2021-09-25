{ config, pkgs, lib, ... }:

{
  hardware.pulseaudio = {
      enable = true;
  };

  environment.systemPackages = with pkgs; [
    pavucontrol
  ];
}