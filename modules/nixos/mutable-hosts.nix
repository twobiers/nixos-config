# A writable /etc/hosts instead of a link into the read-only store.
#
# NixOS stops managing the file; it is seeded once from networking.hosts /
# networking.extraHosts and is yours to edit afterwards. Declarative changes
# only apply after `sudo rm /etc/hosts` and a switch.
{
  config,
  lib,
  ...
}:
let
  hostsContent =
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        address: names: "${address} ${lib.concatStringsSep " " (lib.toList names)}"
      ) config.networking.hosts
    )
    + lib.optionalString (config.networking.extraHosts != "") "\n${config.networking.extraHosts}"
    + "\n";
in
{
  options.my.mutableHosts.enable = lib.mkEnableOption "a writable /etc/hosts, seeded once";

  config = lib.mkIf config.my.mutableHosts.enable {
    environment.etc.hosts.enable = false;

    system.activationScripts.mutableHosts = {
      deps = [ "etc" ];
      text = ''
        if [ ! -e /etc/hosts ]; then
          printf '%s' ${lib.escapeShellArg hostsContent} > /etc/hosts
        fi
      '';
    };
  };
}
