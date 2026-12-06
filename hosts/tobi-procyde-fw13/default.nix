# Work laptop: Framework 13 (AMD), NixOS. Moved here from procyde-nixos
# (branch tobi-config).
#
# Only what is specific to this machine belongs here; everything reusable is
# a `my.*` module, switched on by the work + laptop profiles. Company data
# (internal hosts, clusters) is never written here in plain text: this repo is
# public, so it comes from sops (secrets/hosts/tobi-procyde-fw13.yaml).
{ config, pkgs, ... }:
{
  imports = [ ./hardware.nix ];

  networking.hostName = "tobi-procyde-fw13";

  # secrets/hosts/tobi-procyde-fw13.yaml, decrypted with the host key.
  sops.secrets = {
    # `[name]` sections for `hostenv switch <name>`; wheel may read them.
    "hostenv/environments" = {
      group = "wheel";
      mode = "0440";
    };
    # Always-active entries (local test domains, a dev cluster), read by dnsmasq.
    "hosts/static" = {
      owner = "dnsmasq";
      restartUnits = [ "dnsmasq.service" ];
    };
  };

  my.hostenv = {
    enable = true;
    environmentsFile = config.sops.secrets."hostenv/environments".path;
    staticHostsFile = config.sops.secrets."hosts/static".path;
  };
  # Runtime edits to /etc/hosts survive rebuilds.
  my.mutableHosts.enable = true;

  my = {
    hardware = {
      framework13.enable = true;
      fingerprint.enable = true;
      tpm2.enable = true;
      yubikey.enable = true;
    };
    firefox.enable = true;
    protonvpn.enable = true;
    virtualisation = {
      podman.enable = true;
      docker.enable = true;
      libvirt.enable = true;
    };
  };

  # Pinned on purpose; when nixpkgs drops this series, evaluation fails and
  # it's time to pick the next one deliberately.
  boot.kernelPackages = pkgs.linuxKernel.packages.linux_7_3;

  # Docking station: libinput ignores its keyboard (any Cherry, vendor 046a)
  # and mouse (HP 128 Laser, 0461:594a). Must be set on the input device
  # itself; ENV on the USB parent does not propagate.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="input", ATTRS{idVendor}=="046a", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    ACTION=="add", SUBSYSTEM=="input", ATTRS{idVendor}=="0461", ATTRS{idProduct}=="594a", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  '';

  networking = {
    enableIPv6 = false;
    networkmanager.wifi.powersave = false;
    firewall.logRefusedConnections = true;
  };

  # (Mesa itself comes with hardware.graphics.)
  environment.systemPackages = with pkgs; [
    gjs
    vulkan-validation-layers
  ];

  # Remember the sudo password for 60 minutes instead of 5.
  security.sudo.extraConfig = "Defaults timestamp_timeout=60";

  system.stateVersion = "26.05"; # Set once at install time; do not bump.
}
