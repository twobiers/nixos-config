# Settings for developer tools that don't need a module of their own.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Testcontainers rewrites this file itself, so it is only created when
  # missing instead of being a read-only Home Manager link.
  testcontainersDefaults = pkgs.writeText "testcontainers.properties" ''
    docker.client.strategy=org.testcontainers.dockerclient.UnixSocketClientProviderStrategy
    testcontainers.reuse.enable=true
  '';
in
{
  options.my.dev.enable = lib.mkEnableOption "developer tool settings";

  config = lib.mkIf config.my.dev.enable {
    home.file.".sqliterc".text = ''
      .mode column
      .headers on
      .nullvalue NULL
      pragma foreign_keys = ON;
    '';

    home.activation.testcontainersProperties = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -e "$HOME/.testcontainers.properties" ]; then
        run install -m 0644 ${testcontainersDefaults} "$HOME/.testcontainers.properties"
      fi
    '';
  };
}
