# VS Code user settings. VS Code itself comes from Microsoft's apt repo /
# installer; Home Manager only merges a baseline into the live config, so
# settings stay editable in VS Code (a Nix-managed read-only settings.json
# would break the settings UI). See vscode-sync.py for the merge rules.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  baseline = pkgs.runCommand "vscode-baseline" { } ''
    mkdir $out
    cp ${./settings.json} $out/settings.json
    cp ${./keybindings.json} $out/keybindings.json
  '';
  target = "${config.xdg.configHome}/Code/User";

  # Same merge on demand: `vscode-sync --dry-run` shows what a switch would change.
  vscode-sync = pkgs.writeShellScriptBin "vscode-sync" ''
    exec ${lib.getExe pkgs.python3} ${./vscode-sync.py} ${baseline} ${target} "$@"
  '';
in
{
  options.my.vscode.enable = lib.mkEnableOption "VS Code settings baseline";

  config = lib.mkIf config.my.vscode.enable {
    home.packages = [ vscode-sync ];

    home.activation.vscodeSync = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${lib.getExe vscode-sync}
    '';
  };
}
