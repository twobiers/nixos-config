# User fonts. Separate from my.desktop so they can be installed on a
# non-NixOS machine before GUI apps from nixpkgs are set up there.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.fonts;
in
{
  options.my.fonts = {
    enable = lib.mkEnableOption "user fonts";
    packages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ pkgs.nerd-fonts.jetbrains-mono ];
      description = "Font packages to install.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Lets fontconfig find fonts in the Nix profile, also on non-NixOS.
    fonts.fontconfig.enable = true;
    home.packages = cfg.packages;
  };
}
