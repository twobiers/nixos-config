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
  my.desktop.niri.setups.home = {
    # The desk at home: tobi-ubuntu, and tobi-procyde-fw13 docked (lid open,
    # centered below the BenQ).
    laptop = "below";
    laptopAnchor = "PNP(BNQ) BenQ PD2700U ETN4P00736SL0";
    monitors = {
      # Names as `niri msg outputs` reports them (BenQ isn't in the PNP
      # database, so niri shows its make as "PNP(BNQ)"; the LG has no serial
      # string, so its numeric serial is used).
      "PNP(BNQ) BenQ PD2700U ETN4P00736SL0" = {
        mode = "3840x2160";
        scale = 2;
      };
      "LG Electronics LG HDR 4K 0x000282C4" = {
        mode = "3840x2160";
        scale = 2;
        position.x = 1920; # right of the BenQ (1920 logical wide)
      };
    };
  };
}
