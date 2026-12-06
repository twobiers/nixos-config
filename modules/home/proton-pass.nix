# Proton Pass CLI and its SSH agent (serves keys from a Proton Pass vault).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.protonPass;
  socket = "${config.home.homeDirectory}/.ssh/proton-pass-agent.sock";
  # pass-cli encrypts its local session with a key kept in a keyring. On Linux
  # it defaults to the kernel keyring, which is emptied on every reboot and is
  # scoped to a login session; when the key is missing, pass-cli force-logs
  # you out. GNOME Keyring (Secret Service over D-Bus) keeps it persistently.
  # Every pass-cli process must use the same keyring, so the shell and the
  # agent service both get this.
  keyringEnv = {
    PROTON_PASS_LINUX_KEYRING = "dbus";
  };
in
{
  options.my.protonPass = {
    enable = lib.mkEnableOption "Proton Pass CLI";
    sshAgent = {
      enable = lib.mkEnableOption "the Proton Pass SSH agent as a user service";
      vault = lib.mkOption {
        type = lib.types.str;
        default = "Personal";
        description = "Vault whose SSH keys the agent serves.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.proton-pass-cli ];

    home.sessionVariables =
      keyringEnv // lib.optionalAttrs cfg.sshAgent.enable { SSH_AUTH_SOCK = socket; };
    # Also for the whole graphical session, so terminals started from it
    # have it even when Home Manager's shell variables were already loaded.
    systemd.user.sessionVariables = keyringEnv;

    # Mask GNOME Keyring's SSH agent so it can't claim SSH_AUTH_SOCK
    # (a unit file pointing at /dev/null is how systemd masks).
    xdg.configFile = lib.mkIf cfg.sshAgent.enable (
      lib.genAttrs [ "systemd/user/gcr-ssh-agent.service" "systemd/user/gcr-ssh-agent.socket" ] (_: {
        source = config.lib.file.mkOutOfStoreSymlink "/dev/null";
      })
    );

    systemd.user.services.proton-pass-ssh-agent = lib.mkIf cfg.sshAgent.enable {
      Unit = {
        Description = "Proton Pass SSH agent";
        StartLimitIntervalSec = 0;
        # Start only once the desktop session is up, so the login keyring is
        # already unlocked; a locked keyring would force a logout too.
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Environment = lib.mapAttrsToList (n: v: "${n}=${v}") keyringEnv;
        ExecStartPre = "-${lib.getExe' pkgs.coreutils "rm"} -f ${socket}";
        ExecStart = "${lib.getExe' pkgs.proton-pass-cli "pass-cli"} ssh-agent start --socket-path ${socket} --vault-name ${cfg.sshAgent.vault}";
        # Let GUI apps started later in the session find the agent too.
        ExecStartPost = "${config.systemd.user.systemctlPath} --user set-environment SSH_AUTH_SOCK=${socket}";
        Restart = "always";
        RestartSec = 5;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
