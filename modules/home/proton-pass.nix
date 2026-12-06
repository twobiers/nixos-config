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

    home.sessionVariables = lib.mkIf cfg.sshAgent.enable { SSH_AUTH_SOCK = socket; };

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
      };
      Service = {
        ExecStartPre = "-${lib.getExe' pkgs.coreutils "rm"} -f ${socket}";
        ExecStart = "${lib.getExe' pkgs.proton-pass-cli "pass-cli"} ssh-agent start --socket-path ${socket} --vault-name ${cfg.sshAgent.vault}";
        # Let GUI apps started later in the session find the agent too.
        ExecStartPost = "${config.systemd.user.systemctlPath} --user set-environment SSH_AUTH_SOCK=${socket}";
        Restart = "always";
        RestartSec = 5;
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
