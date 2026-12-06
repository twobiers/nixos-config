# Framework Laptop 13 (AMD) with the MediaTek MT7925 Wi-Fi/Bluetooth card
# (RZ717). The workarounds below are all about that card's Bluetooth side.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hardware.framework13;
in
{
  options.my.hardware.framework13.enable = lib.mkEnableOption "Framework 13 (AMD, MT7925) fixes";

  config = lib.mkIf cfg.enable {
    services.fwupd.enable = true;

    # PCIe ASPM puts the card in a low-power state in which its Bluetooth side
    # rejects LE scan commands (EBUSY), breaking HID reconnection.
    boot.kernelParams = [ "mt7925e.disable_aspm=1" ];

    # Split-lock detection throttles any process doing split locks (some
    # games, emulators, VMs) by sleeping it; report only, don't throttle.
    boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;

    # The Bluetooth controller's USB interface (0e8d:0717) autosuspends after
    # 2 s idle, which drops the mouse link. Keep it awake.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", ATTR{idProduct}=="0717", TEST=="power/control", ATTR{power/control}="on"
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", ATTR{idProduct}=="0717", TEST=="power/autosuspend_delay_ms", ATTR{power/autosuspend_delay_ms}="-1"
    '';

    # The controller still wedges now and then after suspend (LE reconnect
    # scans fail with EBUSY). Power-cycling it on resume revives it without
    # re-pairing devices.
    systemd.services.bluetooth-resume-reset = lib.mkIf config.hardware.bluetooth.enable {
      description = "Power-cycle the Bluetooth controller after resume";
      wantedBy = [ "suspend.target" ];
      after = [
        "suspend.target"
        "bluetooth.service"
      ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = pkgs.writeShellScript "bt-resume-reset" ''
          ${pkgs.bluez}/bin/btmgmt --index 0 power off
          ${pkgs.bluez}/bin/btmgmt --index 0 power on
        '';
      };
    };
  };
}
