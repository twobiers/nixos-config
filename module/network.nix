{ config, lib, pkgs, ...}:

{
    config = {
        networking = {
            useDHCP = false;
            interfaces = {
                wlp3s0 = {
                    useDHCP = true;
                };
            };
            nameservers = [
                "1.1.1.1"
                "2606:470dd0:4700:1111"
            ];
            hostName = "nixos"; # Define your hostname.
            networkmanager = {
                enable = true;
                wifi = {
                    powersave = false;
                };
                packages = with pkgs; [
                    networkmanagerapplet
                ];
            };
            firewall.enable = false;
        };
    };
}