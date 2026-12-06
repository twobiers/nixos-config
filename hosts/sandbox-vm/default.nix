# NixOS host. Copy this directory as the starting point for a real machine and
# replace hardware.nix with the one `nixos-generate-config` writes.
{ host, ... }:
{
  imports = [ ./hardware.nix ];

  networking.hostName = "sandbox-vm";

  # Convenience for the VM only. Real hosts: set a hashed password via sops
  # (users.users.<name>.hashedPasswordFile) or `passwd` after install.
  users.users.${host.user}.initialPassword = "changeme";

  virtualisation.vmVariant.virtualisation = {
    memorySize = 4096;
    cores = 4;
  };

  system.stateVersion = "26.11"; # Set once at install time; do not bump.
}
