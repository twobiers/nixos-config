# Games. Enabled by the personal profile on machines with a screen.
# GPU access on non-NixOS hosts comes from targets.genericLinux (core.nix).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.games;
in
{
  options.my.games = {
    enable = lib.mkEnableOption "games";

    # Minecraft: Java Edition through Prism Launcher (nixpkgs dropped Mojang's
    # launcher). Sign in with a Microsoft account; Prism brings the Java
    # runtimes each Minecraft version needs.
    minecraft.enable = lib.mkEnableOption "Minecraft: Java Edition (Prism Launcher)" // {
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = lib.optionals cfg.minecraft.enable [ pkgs.prismlauncher ];
  };
}
