{ config, pkgs, lib, ... }:

{
  config = {
    fonts = {
      fontconfig = {
        enable = true;
        defaultFonts = {
          monospace = [ "JetBrains Mono" "Source Code Pro" "Roboto Mono" ];
          sansSerif = [ "Roboto Regular" ];
          serif = [ "Roboto Slab Regular" ];
        };
      };
      enableDefaultFonts = true;
      enableGhostscriptFonts = true;
      fontDir.enable = true;
      fonts = with pkgs; [
        hack-font
        unifont
        roboto
        source-code-pro
        jetbrains-mono
        powerline-fonts
        
        (nerdfonts.override { fonts = [ "FiraCode" "DroidSansMono" "AnonymousPro" "Ubuntu" "UbuntuMono" ]; })
        font-awesome

        material-icons
      ];
    };

    # create a cache of the font sources, often slow internet connections make it painful to
    # re-download them after a few months
    environment.etc =
      let
        # fonts with src attributes
        font_sources = map (v: v.src) (lib.filter (v: v ? src) config.fonts.fonts);
      in
      builtins.listToAttrs (lib.imap0 (n: v: lib.nameValuePair "src-cache/fonts/${toString n}" { source = builtins.toPath v; }) font_sources);
  };
}