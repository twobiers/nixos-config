# YubiKey: tooling, smart-card access (pcscd) and U2F login through PAM.
#
# Keys are registered once per user with `pamu2fcfg` into
# ~/.config/Yubico/u2f_keys. In the listed PAM services a key touch then
# replaces the password ("sufficient").
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hardware.yubikey;
in
{
  options.my.hardware.yubikey = {
    enable = lib.mkEnableOption "YubiKey: U2F as an alternative to the password, plus tooling";

    u2fServices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "login"
        "sudo"
        "polkit-1"
      ]
      # greetd (Dux Greeter) needs no entry: its PAM stack is login's.
      ++ lib.optional config.services.displayManager.gdm.enable "gdm-password"; # login + lock screen
      defaultText = lib.literalMD "login, sudo, polkit-1, and gdm-password with GDM";
      description = ''
        PAM services where a key touch can replace the password. Not global:
        `security.pam.u2f.enable` would make it sufficient for every service
        (sshd, su, passwd, run0, ...).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.pcscd.enable = true;
    services.udev.packages = [ pkgs.yubikey-personalization ];

    security.pam.u2f.settings.cue = true; # "Please touch the device."
    security.pam.services = lib.genAttrs cfg.u2fServices (_: {
      u2f.enable = true;
    });

    environment.systemPackages = with pkgs; [
      pam_u2f # pamu2fcfg
      yubico-piv-tool
      yubikey-manager
      yubikey-personalization
      yubioath-flutter
    ];
  };
}
