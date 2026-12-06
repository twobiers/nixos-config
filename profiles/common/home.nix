# Personal data that applies on every machine, whatever its context.
{ lib, ... }:
{
  my.shell.enable = lib.mkDefault true;
  my.git.enable = lib.mkDefault true;
  my.nano.enable = lib.mkDefault true;
  my.ssh.enable = lib.mkDefault true;
  my.micro.enable = lib.mkDefault true;
  my.dev.enable = lib.mkDefault true;
  my.mise.enable = lib.mkDefault true;
  my.opencode.enable = lib.mkDefault true;
  my.agentSkills.enable = lib.mkDefault true;

  my.git = {
    # Author per directory; the snippets themselves are in secrets/common.yaml.
    authorOverrides = {
      "gitdir/i:PROCYDE/**" = "author-procyde";
      "gitdir/i:jupiter8595746/**" = "author-jupiter";
    };
    allowedSigners = true;
  };
}
