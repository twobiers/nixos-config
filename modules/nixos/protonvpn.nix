# Proton VPN: the GUI client plus WireGuard tools. Its WireGuard connections
# are dropped by the firewall's reverse-path filter, so that is turned off.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.protonvpn.enable = lib.mkEnableOption "Proton VPN";

  config = lib.mkIf config.my.protonvpn.enable {
    environment.systemPackages = with pkgs; [
      proton-vpn
      wireguard-tools
    ];

    networking.firewall.checkReversePath = false;
  };
}
