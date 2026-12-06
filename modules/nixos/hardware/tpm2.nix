# TPM2: PKCS#11 provider and tools, usable by the desktop user.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
{
  options.my.hardware.tpm2.enable = lib.mkEnableOption "TPM2: PKCS#11, tools, `tss` group";

  config = lib.mkIf config.my.hardware.tpm2.enable {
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
  };
}
