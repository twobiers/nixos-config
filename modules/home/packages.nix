# CLI tools that only need to be on PATH. Installing packages never writes
# dotfiles, so this is safe to use alongside chezmoi from day one.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.packages;
in
{
  options.my.packages = {
    enable = lib.mkEnableOption "the base CLI package set" // {
      default = true;
    };
    extra = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Additional packages, typically set by profiles or hosts.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages =
      (with pkgs; [
        age
        bat
        eza
        fd
        fzf
        gh
        jq
        ripgrep
        starship # binary only for now; config moves with the shell module
        yq-go
        zoxide
      ])
      ++ cfg.extra;
  };
}
