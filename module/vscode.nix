{ lib, config, pkgs, ... }:
with lib;
let
  cfg = config.module.vscode;
in 
{
  options.module.vscode = {
    enable = mkEnableOption "VSCode";
  };
  imports = [
    (fetchTarball "https://github.com/msteen/nixos-vscode-server/tarball/master")
  ];
  config = mkIf cfg.enable {
    services.vscode-server.enable = true;
  };
}
