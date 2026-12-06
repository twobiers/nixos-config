# Desktop apps that run in the background: the vicinae launcher and the
# Nextcloud sync client. Both start with the graphical session.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.apps;
in
{
  options.my.desktop.apps = {
    enable = lib.mkEnableOption "background desktop apps (vicinae, Nextcloud)";
    nextcloud.enable = lib.mkEnableOption "the Nextcloud sync client" // {
      default = host.context == "personal";
      defaultText = lib.literalExpression ''host.context == "personal"'';
    };
  };

  config = lib.mkIf cfg.enable {
    # Settings stay editable in vicinae; declare overrides in `settings` if needed.
    programs.vicinae = {
      enable = true;
      package = pkgs.vicinae; # upstream flake, see overlays/default.nix
      mutableSettings = true;
      systemd.enable = true;
      systemd.autoStart = true;
    };

    services.nextcloud-client = lib.mkIf cfg.nextcloud.enable {
      enable = true;
      startInBackground = true;
    };
  };
}
