# opencode: the CLI from nixpkgs-unstable (it moves fast), plus global config,
# agents and plugins.
# opencode.json is rendered by sops: the procyde base URLs are internal hosts
# and live in secrets/common.yaml (opencode/{pia,bifrost}-url).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.opencode;
  opencode = pkgs.unstable.opencode;

  # Each run in its own systemd user scope. Inside sandboxes (bwrap etc.)
  # there is no user manager, so it runs without the limit there.
  limited = pkgs.writeShellScript "opencode" ''
    # "degraded" (some user unit failed) still has a working manager.
    case "$(${pkgs.systemd}/bin/systemctl --user is-system-running 2>/dev/null)" in
      running | degraded)
        exec ${pkgs.systemd}/bin/systemd-run --user --scope --quiet \
          -p MemoryMax=${cfg.memoryMax} -p MemorySwapMax=0 \
          --unit "opencode-$(date +%s%N)" \
          ${lib.getExe opencode} "$@"
        ;;
    esac
    exec ${lib.getExe opencode} "$@"
  '';
in
{
  options.my.opencode = {
    enable = lib.mkEnableOption "opencode with its configuration";
    memoryMax = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "16G";
      description = ''
        Memory limit for opencode (systemd MemoryMax, no swap), so a runaway
        session can't take the machine down. null: no limit.
      '';
    };
  };

  config = lib.mkIf config.my.opencode.enable {
    home.packages = [
      (
        if cfg.memoryMax == null then
          opencode
        else
          # The package with bin/opencode replaced; completions etc. stay.
          pkgs.symlinkJoin {
            name = "opencode-limited-${opencode.version}";
            paths = [ opencode ];
            postBuild = ''
              rm $out/bin/opencode
              ln -s ${limited} $out/bin/opencode
            '';
            meta.mainProgram = "opencode";
          }
      )
    ];

    sops.secrets = lib.genAttrs [ "opencode/pia-url" "opencode/bifrost-url" ] (_: {
      sopsFile = ../../../secrets/common.yaml;
    });
    sops.templates."opencode.json" = {
      path = "${config.xdg.configHome}/opencode/opencode.json";
      content =
        builtins.replaceStrings
          [ "@PIA_URL@" "@BIFROST_URL@" ]
          [
            config.sops.placeholder."opencode/pia-url"
            config.sops.placeholder."opencode/bifrost-url"
          ]
          (builtins.readFile ./opencode.json);
    };

    # Individual files, not the whole directory: opencode keeps its own
    # package.json, node_modules and service.json next to them.
    xdg.configFile = {
      "opencode/cli.json".source = ./cli.json;
      "opencode/tui.json".source = ./tui.json;
      "opencode/opencode-mem.jsonc".source = ./opencode-mem.jsonc;
      "opencode/AGENTS.md".source = ./AGENTS.md;
      "opencode/agents" = {
        source = ./agents;
        recursive = true;
      };
      "opencode/plugins" = {
        source = ./plugins;
        recursive = true;
      };
    };
  };
}
