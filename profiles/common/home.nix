# Personal data that applies on every machine, whatever its context.
{ ... }:
{
  my.git = {
    # Author per directory; the snippets themselves are in secrets/common.yaml.
    authorOverrides = {
      "gitdir/i:PROCYDE/**" = "author-procyde";
      "gitdir/i:jupiter8595746/**" = "author-jupiter";
    };
    allowedSigners = true;
  };
}
