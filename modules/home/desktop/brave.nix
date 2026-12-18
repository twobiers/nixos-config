# Brave with declared extensions (installed from the Chrome Web Store on
# first start). The password manager's extension comes from the context profile.
{ config, lib, ... }:
let
  cfg = config.my.desktop.brave;
in
{
  options.my.desktop.brave = {
    enable = lib.mkEnableOption "Brave";
    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Chrome Web Store extension IDs.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.brave = {
      enable = true;
      commandLineArgs = [
        "--use-angle=vulkan"
        "--ozone-platform=wayland"
      ];
      extensions = map (id: { inherit id; }) cfg.extensions;
    };
  };
}
