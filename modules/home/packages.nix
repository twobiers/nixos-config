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
    # Also sets RIPGREP_CONFIG_PATH, without which rg ignores its config file.
    programs.ripgrep = {
      enable = true;
      arguments = [
        # Don't flood the terminal with long lines; show a preview instead.
        "--max-columns=150"
        "--max-columns-preview"
        "--type-add=web:*.{html,css,js}*"
        "--glob=!git/*"
        "--colors=line:style:bold"
        "--smart-case"
      ];
    };

    home.packages =
      (with pkgs; [
        age
        bat
        devenv
        eza
        fd
        fzf
        gh
        jq
        starship # binary only for now; config moves with the shell module
        yq-go
        zoxide
      ])
      ++ cfg.extra;
  };
}
