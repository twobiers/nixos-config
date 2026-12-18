# Desktop apps: the vicinae launcher and the Nextcloud sync client (both start
# with the graphical session), and Discord.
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
    enable = lib.mkEnableOption "desktop apps (vicinae, Nextcloud, Discord)";
    nextcloud.enable = lib.mkEnableOption "the Nextcloud sync client" // {
      default = host.context == "personal";
      defaultText = lib.literalExpression ''host.context == "personal"'';
    };
    # From nixpkgs rather than the snap: its wrapper runs natively on Wayland
    # (NIXOS_OZONE_WL, desktop/default.nix), where niri can move it by its
    # title bar, and it reads pasted files from the host instead of a sandbox.
    discord.enable = lib.mkEnableOption "Discord" // {
      default = host.context == "personal";
      defaultText = lib.literalExpression ''host.context == "personal"'';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = lib.optional cfg.discord.enable pkgs.discord;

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
