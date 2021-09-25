{ lib, config, pkgs, ... }:

{
    config = {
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
