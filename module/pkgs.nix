{ config, pkgs, ... }:

{
    config = {
        nixpkgs.config.allowUnfree = true;
    
        environment.systemPackages = with pkgs; [
            vim 
            wget
            git
            firefox
            gcc
            gnumake
            usbutils
            curl
            lsof
            barrier
        ];
    };
}
