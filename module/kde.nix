{ lib, config, pkgs, ... }:
with lib;
let
  cfg = config.module.kde;
in 
{
    options.module.kde = {
        enable = mkEnableOption "KDE Desktop";
    };

    config = mkIf cfg.enable {
        environment.systemPackages = with pkgs; [
            kde-gtk-config
        ];
        services = {
            xserver = {
                desktopManager = {
                    plasma5 = {
                        enable = true;
                    };
                };
                displayManager.sddm = {
                    enable = true;
                    theme = "breeze";
                };
            };
        };
    };
}
