# SSH client. Shared settings live here; each context's host list is a sops
# secret `ssh/config` in secrets/<context>.yaml (it names internal hosts), and
# is included from ~/.ssh/config.
{
  config,
  host,
  lib,
  ...
}:
let
  cfg = config.my.ssh;
  hostsFile = "${config.home.homeDirectory}/.ssh/config.d/${host.context}";
in
{
  options.my.ssh.enable = lib.mkEnableOption "SSH client config managed by Home Manager";

  config = lib.mkIf cfg.enable {
    sops.secrets."ssh/config".path = hostsFile;

    programs.ssh = {
      enable = true;
      # Don't inherit Home Manager's legacy defaults; ssh's own apply.
      enableDefaultConfig = false;

      includes = [ hostsFile ];

      settings."*" = {
        # Keep idle connections (and jump-host chains) alive through NAT.
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
      };
    };
  };
}
