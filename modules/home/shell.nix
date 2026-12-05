# Interactive shell. Intentionally minimal: grow it here rather than copying
# the old rc.d files across wholesale.
{ config, lib, ... }:
let
  cfg = config.my.shell;
in
{
  options.my.shell.enable = lib.mkEnableOption "zsh managed by Home Manager";

  config = lib.mkIf cfg.enable {
    programs = {
      zsh = {
        enable = true;
        dotDir = "${config.xdg.configHome}/zsh";
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        history = {
          path = "${config.xdg.stateHome}/zsh/history";
          size = 100000;
          save = 100000;
          ignoreDups = true;
          share = true;
        };
      };

      starship.enable = true;
      zoxide.enable = true;
      fzf.enable = true;
      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
  };
}
