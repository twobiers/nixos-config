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

  # niri monitor setups (modules/home/desktop/niri.nix): all of them on every
  # host, each applies whenever its monitors are connected.
  # TODO: IDs are placeholders until checked with `niri msg outputs`.
  my.desktop.niri.setups.home = {
    # The desk at home: tobi-ubuntu, and tobi-procyde-fw13 docked (lid open,
    # below the monitors).
    laptop = "below";
    monitors = {
      "TODO make model serial" = {
        mode = "3840x2160";
        scale = 2;
      };
      "TODO make model serial 2" = {
        mode = "3840x2160";
        scale = 2;
        position.x = 1920; # right of the first (1920 logical wide)
      };
    };
  };
}
