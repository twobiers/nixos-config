{ config, pkgs, ... }:

{
    nixpkgs.config.allowUnfree = true;
    
    environment.systemPackages = with pkgs; [
        kde-gtk-config
        vim 
        wget
        git
        firefox
        open-vm-tools
        gcc
        gnumake
        usbutils
        curl
        lsof
    ];
}