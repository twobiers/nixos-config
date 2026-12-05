{ lib, ... }:
{
  # SSH keys (and git signing) come from Proton Pass's agent.
  home.sessionVariables.SSH_AUTH_SOCK = "$HOME/.ssh/proton-pass-agent.sock";

  my.git = {
    name = lib.mkDefault "twobiers";
    email = lib.mkDefault "22715034+twobiers@users.noreply.github.com";
    signingKey = lib.mkDefault "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPfB6/nY629IGXurXkuYYdxduncOUwoyAgsBRoWHAlHB tobi@pop-os";
  };
}
