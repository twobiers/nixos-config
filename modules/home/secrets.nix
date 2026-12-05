# sops-nix for user secrets. Decrypted at activation into
# $XDG_RUNTIME_DIR/secrets.d and symlinked to each secret's `path`.
#
# Secrets file per context: secrets/<context>.yaml (see .sops.yaml).
# It is only wired up once that file exists, so the config builds before
# you have created any secrets.
{
  config,
  host,
  lib,
  ...
}:
let
  secretsFile = ../../secrets/${host.context}.yaml;
in
{
  sops = {
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
    defaultSopsFile = lib.mkIf (builtins.pathExists secretsFile) secretsFile;

    # Example, put in a profile or module once secrets/<context>.yaml exists:
    # secrets."ssh/config" = {
    #   path = "${config.home.homeDirectory}/.ssh/config.d/${host.context}";
    # };
  };
}
