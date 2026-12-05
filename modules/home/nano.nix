# nano with syntax highlighting (galenguyer/nano-syntax-highlighting,
# pinned as a non-flake input in flake.nix).
{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.my.nano;
in
{
  options.my.nano.enable = lib.mkEnableOption "nano syntax highlighting";

  config = lib.mkIf cfg.enable {
    home.file.".nanorc".text = ''
      include "${inputs.nano-syntax-highlighting}/*.nanorc"
    '';
  };
}
