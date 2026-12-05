# mise for language runtimes. The global toolset below is declarative; the
# main config file stays writable so `mise use -g` still works for one-offs.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.mise.enable = lib.mkEnableOption "mise runtime manager";

  config = lib.mkIf config.my.mise.enable {
    programs.mise = {
      enable = true;
      # Fast-moving tool: take it from unstable so it doesn't lag weeks behind.
      package = pkgs.unstable.mise;
      mutableSettings = true;
      globalConfig.tools = {
        go = "latest";
        node = "latest";
        python = "latest";
        uv = "latest";
        java = "temurin";
      };
    };
  };
}
