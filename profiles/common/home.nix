# Personal data that applies on every machine, whatever its context.
{ lib, ... }:
{
  my.nano.enable = lib.mkDefault true;
  my.ssh.enable = lib.mkDefault true;

  my.git = {
    # Author per directory; the snippets themselves are in secrets/common.yaml.
    authorOverrides = {
      "gitdir/i:PROCYDE/**" = "author-procyde";
      "gitdir/i:jupiter8595746/**" = "author-jupiter";
    };
    allowedSigners = true;
  };
}
