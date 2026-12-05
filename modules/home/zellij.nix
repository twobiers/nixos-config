# zellij terminal multiplexer. Started by hand, not from every shell.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.zellij.enable = lib.mkEnableOption "zellij";

  config = lib.mkIf config.my.zellij.enable {
    programs.zellij = {
      enable = true;
      enableZshIntegration = false;
      settings = {
        theme = "catppuccin-mocha";
        default_layout = "compact";
        default_mode = "locked";
        copy_command = "${pkgs.wl-clipboard}/bin/wl-copy";
        copy_on_select = true;
        mouse_mode = true;
        pane_frames = false;
        scroll_buffer_size = 50000;
      };
    };
  };
}
