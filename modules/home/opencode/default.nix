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
{
  options.my.opencode.enable = lib.mkEnableOption "opencode with its configuration";

  config = lib.mkIf config.my.opencode.enable {
    home.packages = [ pkgs.unstable.opencode ];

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
