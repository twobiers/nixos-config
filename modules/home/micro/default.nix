# micro, the default $EDITOR (see shell module).
{ config, lib, ... }:
{
  options.my.micro.enable = lib.mkEnableOption "micro editor";

  config = lib.mkIf config.my.micro.enable {
    programs.micro = {
      enable = true;
      # Read-only now: `set` inside micro won't persist; change it here instead.
      settings.colorscheme = "github-dark";
    };
    xdg.configFile."micro/colorschemes/github-dark.micro".source = ./github-dark.micro;
  };
}
