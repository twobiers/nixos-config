# Work laptop: Framework 13 (AMD), NixOS. Moved here from procyde-nixos
# (branch tobi-config).
#
# Only what is specific to this machine belongs here; everything reusable is
# a `my.*` module, switched on by the work + laptop profiles. Company data
# (internal hosts, clusters) is never written here in plain text: this repo is
# public, so it comes from sops (secrets/hosts/tobi-procyde-fw13.yaml).
{ ... }:
{
  imports = [ ./hardware.nix ];

  networking.hostName = "tobi-procyde-fw13";

  system.stateVersion = "26.05"; # Set once at install time; do not bump.
}
