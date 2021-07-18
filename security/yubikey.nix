{ config, pkgs, lib, ... }:

{
  services.udev.packages = with pkgs; [ yubikey-personalization ];

  environment.shellInit = ''
    export GPG_TTY="$(tty)"
    gpg-connect-agent /bye
    export SSH_AUTH_SOCK="/run/user/$UID/gnupg/S.gpg-agent.ssh"
  '';

  # For smartcards
  services.pcscd.enable = true;

  # Disable Gnome Keyring
  services.gnome.gnome-keyring.enable = lib.mkForce false;


  # Use gpg-agent instead of system-wide ssh-agent
  programs.ssh.startAgent = false;
  # programs.ssh.askPassword = "${pkgs.x11_ssh_askpass}/libexec/x11-ssh-askpass";
  programs.gnupg = {
    agent.enable = true;
    agent.enableSSHSupport = true;
    agent.enableExtraSocket = true;
    agent.enableBrowserSocket = true;
    dirmngr.enable = true;
  };

  environment.systemPackages = with pkgs; [
    yubico-piv-tool
    yubikey-personalization

    gnupg
    pass
    #(pass.withExtensions (p: with p; [ pass-audit])) # 2020-06-18: broken in nixpkgs
  ] ++ lib.optionals (config.services.xserver.enable) [
    yubioath-desktop
    yubikey-personalization-gui
  ];  

  systemd.services.gpg-key-import = {
    description = "Import gpg keys";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      User = "tobi";
    };
    script = ''
      ${lib.getBin pkgs.gnupg}/bin/gpg --import ${../keys/tobiashund-yubikey.asc}
      ${lib.getBin pkgs.gnupg}/bin/gpg --import-ownertrust ${../keys/ownertrust.txt}
    '';
  };
}
