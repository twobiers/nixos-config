# Desktop apps: the Nextcloud sync client (starts with the graphical session),
# Discord and JDownloader.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.apps;

  # JDownloader isn't in nixpkgs, and it updates itself in place, so it can't
  # live in the store. The launcher fetches the bootstrap JDownloader.jar into
  # a writable dir on first start; JDownloader keeps itself current from there.
  jdownloaderDir = "${config.xdg.dataHome}/jdownloader";
  jdownloader = pkgs.writeShellApplication {
    name = "jdownloader";
    runtimeInputs = [
      pkgs.curl
      pkgs.jre
    ];
    text = ''
      dir=${lib.escapeShellArg jdownloaderDir}
      mkdir -p "$dir"
      if [ ! -f "$dir/JDownloader.jar" ]; then
        curl -fL --proto '=https' -o "$dir/JDownloader.jar.part" \
          https://installer.jdownloader.org/JDownloader.jar
        mv "$dir/JDownloader.jar.part" "$dir/JDownloader.jar"
      fi
      # Swing runs under XWayland (xwayland-satellite in niri), which has no
      # reparenting window manager: without this, windows stay blank/grey.
      export _JAVA_AWT_WM_NONREPARENTING=1
      cd "$dir"
      exec java -Dawt.useSystemAAFontSettings=on -jar JDownloader.jar "$@"
    '';
  };
in
{
  options.my.desktop.apps = {
    enable = lib.mkEnableOption "desktop apps (Nextcloud, Discord)";
    nextcloud.enable = lib.mkEnableOption "the Nextcloud sync client" // {
      default = host.context == "personal";
      defaultText = lib.literalExpression ''host.context == "personal"'';
    };
    # NixOS only. From nixpkgs rather than the snap: its wrapper runs natively
    # on Wayland (NIXOS_OZONE_WL, desktop/default.nix), where niri can move it
    # by its title bar, and it reads pasted files from the host instead of a
    # sandbox. On Ubuntu its bubblewrap FHS env is blocked by AppArmor's
    # unprivileged-userns restriction; there the official .deb (`just discord`)
    # is used, which Ubuntu's `Discord` AppArmor profile allows.
    discord.enable = lib.mkEnableOption "Discord" // {
      default = host.context == "personal" && host.nixos;
      defaultText = lib.literalExpression ''host.context == "personal" && host.nixos'';
    };
    jdownloader.enable = lib.mkEnableOption "JDownloader" // {
      default = host.context == "personal";
      defaultText = lib.literalExpression ''host.context == "personal"'';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages =
      lib.optional cfg.discord.enable pkgs.discord ++ lib.optional cfg.jdownloader.enable jdownloader;

    xdg.desktopEntries.jdownloader = lib.mkIf cfg.jdownloader.enable {
      name = "JDownloader";
      genericName = "Download Manager";
      exec = "jdownloader";
      # Only there once JDownloader has run and pulled its files.
      icon = "${jdownloaderDir}/themes/standard/org/jdownloader/images/logo/jd_logo_128_128.png";
      categories = [
        "Network"
        "FileTransfer"
      ];
    };

    services.nextcloud-client = lib.mkIf cfg.nextcloud.enable {
      enable = true;
      startInBackground = true;
    };
  };
}
