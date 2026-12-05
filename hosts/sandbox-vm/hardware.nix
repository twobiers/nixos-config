# Placeholder hardware config so the host evaluates. Real hosts use the output
# of `nixos-generate-config --show-hardware-config`.
{ ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
}
