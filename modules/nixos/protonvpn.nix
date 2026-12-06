# Proton VPN: the GUI client plus WireGuard tools. Its WireGuard connections
# are dropped by the strict reverse-path filter; "loose" lets them through
# and still drops packets from addresses no route leads back to. (The old
# work config turned the check off; go back to `false` if the VPN breaks.)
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

    networking.firewall.checkReversePath = "loose";
  };
}
