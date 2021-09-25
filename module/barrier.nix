{ lib, config, pkgs, ... }:
with lib;
let
  cfg = config.module.barrier;
in 
{
    options.module.barrier = {
        enable = mkEnableOption "Barrier";
    };
    config = mkIf cfg.enable {
        networking.firewall.allowedTCPPorts = [ 24800 3389 ];
        environment.systemPackages = with pkgs; [
            barrier
        ];
    };
}