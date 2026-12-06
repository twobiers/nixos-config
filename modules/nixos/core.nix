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
      # vicinae (flake.nix) isn't built by Hydra.
      extra-substituters = [ "https://vicinae.cachix.org" ];
      extra-trusted-public-keys = [
        "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
      ];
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
  # English, with German formats (as an Ubuntu install with region Germany):
  # weeks start on Monday, 24 h clock, metric, A4, euro. Desktop shells (DMS,
  # GNOME) take their week start, clock and units from here.
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  i18n.extraLocaleSettings = lib.genAttrs [
    "LC_ADDRESS"
    "LC_IDENTIFICATION"
    "LC_MEASUREMENT"
    "LC_MONETARY"
    "LC_NAME"
    "LC_NUMERIC"
    "LC_PAPER"
    "LC_TELEPHONE"
    "LC_TIME"
  ] (_: lib.mkDefault "de_DE.UTF-8");

  # German keyboard on the console, on the login screen (GDM, or Dux Greeter
  # in desktop.nix) and as the X11 default. Inside the
  # GNOME session the user's input-sources (gnome.nix) apply.
  console.keyMap = lib.mkDefault "de-latin1-nodeadkeys";
  services.xserver.xkb = {
    layout = lib.mkDefault "de";
    variant = lib.mkDefault "nodeadkeys";
  };

  # Run unpatched dynamic binaries (downloaded tools, language servers, ...).
  programs.nix-ld.enable = lib.mkDefault true;

  networking.networkmanager.enable = lib.mkDefault true;

  programs.zsh = {
    enable = true;
    # Home Manager's zsh config runs compinit; don't do it twice.
    enableGlobalCompInit = false;
  };

  users.users.${host.user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };

  # What a distro install has anyway (Ubuntu gets these from apt).
  environment.systemPackages = with pkgs; [
    bubblewrap
    dnsutils # dig, nslookup
    file
    git
    tmux
    unzip
    vim
    wl-clipboard
    zip
  ];
}
