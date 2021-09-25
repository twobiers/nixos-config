{ config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./default.nix
    ];

  config = {
    # Use the GRUB 2 boot loader.
    boot.loader.systemd-boot.enable = true;

    # Set your time zone.
    time.timeZone = "Europe/Berlin";

    services = {
      openssh = {
        enable = true;
      };
      xserver = {
        enable = true;
        layout = "de";
        displayManager = {
          sddm = {
            enable = true;
            theme = "breeze";
          };
        };
      };
    };

    virtualisation = {
      docker.enable = true;
    };

    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true; # so that gtk works properly
      extraPackages = with pkgs; [
        swaylock
        swayidle
        wl-clipboard
        mako # notification daemon
        alacritty # Alacritty is the default terminal in the config
        dmenu # Dmenu is the default in the config but i recommend wofi since its wayland native
      ];
    };

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "21.05"; # Did you read the comment?
  };
}

