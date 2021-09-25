{ config, lib, pkgs, ... }:

{
    config = {
        networking.firewall.allowedTCPPorts = [ 24800 3389 ];
        environment.systemPackages = with pkgs; [
            barrier
        ];
    };
}