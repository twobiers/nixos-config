# System-wide Firefox with hardware video decoding and WebGPU. System-level
# (not Home Manager) so policies, e.g. force-installed extensions, apply.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.firefox = {
    enable = lib.mkEnableOption "Firefox with GPU acceleration";
    vicinae = lib.mkEnableOption "the vicinae browser extension and its native host" // {
      default = config.my.desktop.enable;
      defaultText = lib.literalExpression "config.my.desktop.enable";
    };
  };

  config = lib.mkIf config.my.firefox.enable (
    lib.mkMerge [
      {
        programs.firefox = {
          enable = true;
          preferences = {
            "gfx.webrender.all" = true;
            "layers.gpu-process.enabled" = true;
            "media.ffmpeg.vaapi.enabled" = true;
            "media.hardware-video-decoding.force-enabled" = true;
            "dom.webgpu.enabled" = true;
            "webgl.enable-webgl2" = true;
            "browser.sessionstore.interval" = 30000;
          };
        };

        environment.sessionVariables.MOZ_ENABLE_WAYLAND = "1";
      }

      (lib.mkIf config.my.firefox.vicinae {
        programs.firefox = {
          nativeMessagingHosts.packages = [ pkgs.vicinae ];
          policies.ExtensionSettings."firefox@vicinae.com" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/vicinae/addon.xpi";
          };
        };
      })
    ]
  );
}
