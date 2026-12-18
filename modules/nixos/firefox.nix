# System-wide Firefox with hardware video decoding and WebGPU. System-level
# (not Home Manager) so policies, e.g. force-installed extensions, apply.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.firefox.enable = lib.mkEnableOption "Firefox with GPU acceleration";

  config = lib.mkIf config.my.firefox.enable {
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
  };
}
