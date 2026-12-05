# Audio: PipeWire/WirePlumber user overrides (drop-ins on top of the system
# config, so they work with the distro's or NixOS' PipeWire) and easyeffects.
{ config, lib, ... }:
let
  cfg = config.my.desktop.audio;
in
{
  options.my.desktop.audio.enable = lib.mkEnableOption "audio tweaks and easyeffects";

  config = lib.mkIf cfg.enable {
    xdg.configFile = {
      "pipewire/pipewire.conf.d/10-clock.conf".source = ./10-clock.conf;
      "wireplumber/wireplumber.conf.d/51-disable-suspension.conf".source = ./51-disable-suspension.conf;
      "wireplumber/wireplumber.conf.d/52-fiio-k5-pro.conf".source = ./52-fiio-k5-pro.conf;
    };

    # Presets, IRs and rnnoise models in ~/.config/easyeffects stay user-managed.
    services.easyeffects.enable = true;
  };
}
