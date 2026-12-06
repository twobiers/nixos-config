# Switchable hosts entries without rebuilding, through a local dnsmasq that
# also becomes the system resolver.
#
# Environments that share domain names (the same names on different racks)
# can't coexist in /etc/hosts. Their entries live in a dnsmasq addn-hosts
# file instead, which `hostenv switch <name>` swaps at runtime.
#
# All environments are read from one file (usually a sops secret, so their
# names and addresses stay encrypted) with a `[name]` line before each
# environment's hosts lines. Files in ~/.config/hostenv/<name> work too and
# take precedence.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hostenv;

  envHostsFile = "/var/lib/dnsmasq/env-hosts";
  envNameFile = "/var/lib/dnsmasq/env-hosts.name";
  envFile = if cfg.environmentsFile == null then "" else cfg.environmentsFile;

  hostenvScript = ''
    set -euo pipefail
    envs=${lib.escapeShellArg envFile}

    usage() {
      echo "usage: hostenv                 # show active environment"
      echo "       hostenv list            # list available environments"
      echo "       hostenv switch <name>   # activate environment"
      echo "       hostenv off             # deactivate (no environment entries)"
    }

    reload() {
      sudo systemctl reload dnsmasq.service
    }

    names() {
      if [ -n "$envs" ] && [ -r "$envs" ]; then
        sed -n 's/^\[\(.*\)\]$/\1/p' "$envs"
      fi
    }

    # Hosts lines of one environment from the shared file.
    section() {
      awk -v want="[$1]" '/^\[.*\]$/ { on = ($0 == want); next } on' "$envs"
    }

    case "''${1:-}" in
      "")
        if [ -s ${envNameFile} ]; then
          echo "active: $(cat ${envNameFile})"
        else
          echo "no environment active"
        fi
        ;;
      list)
        echo "available environments:"
        names | sed 's/^/  /'
        for f in "$HOME"/.config/hostenv/*; do
          [ -f "$f" ] && echo "  $(basename "$f") (user)"
        done
        ;;
      off)
        sudo sh -c ": > ${envHostsFile}"
        sudo rm -f ${envNameFile}
        reload
        echo "environment deactivated"
        ;;
      -h | --help)
        usage
        ;;
      switch)
        [ $# -eq 2 ] || { usage >&2; exit 1; }
        name="$2"
        if [ -f "$HOME/.config/hostenv/$name" ]; then
          sudo install -m 0644 "$HOME/.config/hostenv/$name" ${envHostsFile}
        elif names | grep -qxF -- "$name"; then
          section "$name" | sudo tee ${envHostsFile} >/dev/null
        else
          echo "no such environment: $name" >&2
          exit 1
        fi
        echo "$name" | sudo tee ${envNameFile} >/dev/null
        reload
        echo "environment '$name' active"
        ;;
      *)
        usage >&2
        exit 1
        ;;
    esac
  '';

  hostenvCompletion = pkgs.writeText "_hostenv" ''
    #compdef hostenv
    _hostenv() {
      local -a envs cmds
      local f
      if [[ -r ${envFile} ]]; then
        for f in ''${(f)"$(sed -n 's/^\[\(.*\)\]$/\1/p' ${envFile})"}; do
          envs+=("$f:environment")
        done
      fi
      for f in ~/.config/hostenv/*(N); do
        envs+=("''${f:t}:user environment")
      done
      cmds=(
        'switch:activate an environment'
        'list:list available environments'
        'off:deactivate the active environment'
      )
      if [[ $CURRENT -ge 3 && $words[2] == switch ]]; then
        _describe -t environments 'environment' envs
      else
        _describe -t commands 'subcommand' cmds
      fi
    }
    _hostenv "$@"
  '';

  hostenv = pkgs.symlinkJoin {
    name = "hostenv";
    paths = [ (pkgs.writeShellScriptBin "hostenv" hostenvScript) ];
    postBuild = ''
      install -Dm0644 ${hostenvCompletion} $out/share/zsh/site-functions/_hostenv
    '';
  };
in
{
  options.my.hostenv = {
    enable = lib.mkEnableOption "switchable hosts environments through a local dnsmasq (`hostenv`)";

    environmentsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Runtime path of the environments file (`[name]` sections), readable by the user.";
    };

    fallbackServers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "1.1.1.1"
        "9.9.9.9"
      ];
      description = ''
        Upstream DNS servers used in addition to the ones NetworkManager
        learns (DHCP, VPN), which reach dnsmasq through resolvconf.
      '';
    };

    staticHostsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Runtime path of a hosts file that is always active, readable by dnsmasq.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.dnsmasq = {
      enable = true;
      # During a switch, NetworkManager may still hold :53 for a moment; keep
      # retrying instead of hitting the start limit.
      alwaysKeepRunning = true;
      resolveLocalQueries = true;
      settings = {
        # Loopback only: 0.0.0.0:53 would collide with libvirt's dnsmasq.
        listen-address = [ "127.0.0.1" ];
        bind-interfaces = true;
        # Re-read on reload (SIGHUP), which `hostenv` does after swapping the file.
        addn-hosts = [ envHostsFile ] ++ lib.optional (cfg.staticHostsFile != null) cfg.staticHostsFile;
        # Upstreams: NetworkManager's (DHCP, VPN) arrive through resolvconf in
        # /etc/dnsmasq-resolv.conf (resolveLocalQueries sets that up), while
        # resolv.conf points at this dnsmasq.
        server = cfg.fallbackServers;
      };
    };

    systemd.services.dnsmasq.serviceConfig.RestartSec = lib.mkDefault "3s";

    # The dnsmasq service creates /var/lib/dnsmasq and chowns it to dnsmasq.
    systemd.tmpfiles.rules = [ "f ${envHostsFile} 0644 dnsmasq dnsmasq -" ];

    environment.systemPackages = [ hostenv ];
  };
}
