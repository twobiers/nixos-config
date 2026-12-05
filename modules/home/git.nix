# Git. Identity and signing key come from the context profile
# (profiles/personal, profiles/work), everything else is shared.
{ config, lib, ... }:
let
  cfg = config.my.git;
in
{
  options.my.git = {
    enable = lib.mkEnableOption "git managed by Home Manager";
    name = lib.mkOption { type = lib.types.str; };
    email = lib.mkOption { type = lib.types.str; };
    signingKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "SSH public key used to sign commits; null disables signing.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;
      signing = lib.mkIf (cfg.signingKey != null) {
        format = "ssh";
        key = "key::${cfg.signingKey}";
        signByDefault = true;
      };
      settings = {
        user = { inherit (cfg) name email; };
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        fetch.prune = true;
        rebase = {
          autoSquash = true;
          autoStash = true;
        };
        merge.conflictStyle = "zdiff3";
        diff.algorithm = "histogram";
      };
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
    };
  };
}
