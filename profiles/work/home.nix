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

  # Password logins for some work hosts: ssh/scp wrappers (zsh) hand the
  # prompt to ~/.ssh/askpass, which answers only for user@host pairs in
  # ~/.ssh/askpass.allow, from 1Password. All three are encrypted because they
  # name internal infrastructure.
  sops.secrets = {
    "zsh/ssh-work".path = "${config.xdg.configHome}/zsh/ssh-work.zsh";
    "ssh/askpass" = {
      path = "${config.home.homeDirectory}/.ssh/askpass";
      mode = "0500";
    };
    "ssh/askpass-allow".path = "${config.home.homeDirectory}/.ssh/askpass.allow";
  };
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
