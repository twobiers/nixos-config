# Authentication hardware: YubiKey (U2F for login/sudo), TPM2 and the
# fingerprint reader.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hardware;
in
{
  options.my.hardware = {
    yubikey.enable = lib.mkEnableOption "YubiKey: U2F for login and sudo, plus tooling";
    tpm2.enable = lib.mkEnableOption "TPM2: PKCS#11, tools, `tss` group";
    fingerprint.enable = lib.mkEnableOption "the fingerprint reader (fprintd), not used for sudo";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.yubikey.enable {
      services.pcscd.enable = true;
      services.udev.packages = [ pkgs.yubikey-personalization ];

      # Keys are registered in ~/.config/Yubico/u2f_keys (pamu2fcfg).
      security.pam.u2f = {
        enable = true;
        settings.cue = true;
      };
      security.pam.services = {
        login.u2fAuth = true;
        sudo.u2fAuth = true;
      };

      environment.systemPackages = with pkgs; [
        pam_u2f
        yubico-piv-tool
        yubikey-manager
        yubikey-personalization
        yubioath-flutter
      ];
    })

    (lib.mkIf cfg.tpm2.enable {
      security.tpm2 = {
        enable = true;
        pkcs11.enable = true; # /run/current-system/sw/lib/libtpm2_pkcs11.so
        tctiEnvironment.enable = true; # TPM2TOOLS_TCTI, TPM2_PKCS11_TCTI
      };
      users.users.${host.user}.extraGroups = [ "tss" ];
      environment.systemPackages = with pkgs; [
        tpm2-pkcs11
        tpm2-tools
        tpm2-tss
      ];
    })

    (lib.mkIf cfg.fingerprint.enable {
      services.fprintd.enable = true;
      environment.systemPackages = [ pkgs.fprintd ];
      # Not for sudo: it would also prompt non-interactive `sudo -S` (Ansible).
      # Restricting it to TTYs via pam_succeed_if is still unsolved.
      security.pam.services.sudo.fprintAuth = false;
    })
  ];
}
