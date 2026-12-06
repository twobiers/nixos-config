# Fingerprint reader (fprintd), for login and the lock screen but not sudo.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.hardware.fingerprint.enable =
    lib.mkEnableOption "the fingerprint reader (fprintd), not used for sudo";

  config = lib.mkIf config.my.hardware.fingerprint.enable {
    services.fprintd.enable = true;
    environment.systemPackages = [ pkgs.fprintd ];
    # Not for sudo: it would also prompt non-interactive `sudo -S` (Ansible).
    # Restricting it to TTYs via pam_succeed_if is still unsolved.
    security.pam.services.sudo.fprintAuth = false;
  };
}
