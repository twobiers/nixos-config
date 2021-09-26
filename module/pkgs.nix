{ config, pkgs, ... }:

{
    config = {   
        # Not in the FOSS church, allowing globally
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
            nodejs-14_x
            playerctl
            brightnessctl
        ];
    };
}
