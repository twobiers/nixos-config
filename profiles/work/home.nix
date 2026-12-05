{
  config,
  lib,
  pkgs,
  ...
}:
{
  my.git = {
    name = lib.mkDefault "twobiers"; # TODO: work identity
    email = lib.mkDefault "22715034+twobiers@users.noreply.github.com"; # TODO: work email
    # signingKey = "ssh-ed25519 AAAA...";
  };

  # SSH keys (and git signing) come from 1Password's agent.
  home.sessionVariables.SSH_AUTH_SOCK = "$HOME/.1password/agent.sock";

  my.kubernetes.enable = lib.mkDefault true;

  # ssh/scp wrappers that use 1Password askpass for some work hosts
  # (kept encrypted because it names internal infrastructure).
  sops.secrets."zsh/ssh-work".path = "${config.xdg.configHome}/zsh/ssh-work.zsh";
  programs.zsh.initContent = lib.mkIf config.my.shell.enable ''
    [[ -r ${config.sops.secrets."zsh/ssh-work".path} ]] && source ${
      config.sops.secrets."zsh/ssh-work".path
    }
  '';

  my.packages.extra = with pkgs; [
    kubernetes-helm
    k9s
  ];
}
