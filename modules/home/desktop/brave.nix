# Brave with declared extensions (installed from the Chrome Web Store on
# first start) and the vicinae browser integration. The password manager's
# extension comes from the context profile.
{ config, lib, ... }:
let
  cfg = config.my.desktop.brave;
  vicinae = config.programs.vicinae;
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
      extensions =
        map (id: { inherit id; }) cfg.extensions
        ++ lib.optional vicinae.enable { id = "kcmipingpfbohfjckomimmahknoddnke"; }; # Vicinae Integration
      # HM only wires vicinae into its own google-chrome and firefox.
      nativeMessagingHosts = lib.optional vicinae.enable vicinae.package;
    };
  };
}
