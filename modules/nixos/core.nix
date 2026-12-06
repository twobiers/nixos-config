# Baseline for every NixOS machine.
{
  host,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ "@wheel" ];
      auto-optimise-store = true;
    };
    # `nix run nixpkgs#foo` uses the same nixpkgs as the system.
    registry.nixpkgs.flake = inputs.nixpkgs;
    channel.enable = false;
  };

  # nh: nicer rebuilds (`nh os switch`) and garbage collection.
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 14d --keep 5";
    };
  };

  # UEFI + systemd-boot. Boot counting: if a generation fails to boot
  # repeatedly, systemd-boot falls back to the previous entry on its own.
  boot.loader = {
    systemd-boot.enable = lib.mkDefault true;
    systemd-boot.bootCounting.enable = lib.mkDefault true;
    efi.canTouchEfiVariables = lib.mkDefault true;
  };

  time.timeZone = lib.mkDefault "Europe/Berlin";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";

  networking.networkmanager.enable = lib.mkDefault true;

  programs.zsh.enable = true;

  users.users.${host.user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };

  environment.systemPackages = with pkgs; [
    git
    vim
  ];
}
