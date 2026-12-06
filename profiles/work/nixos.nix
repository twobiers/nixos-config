# Work machines: 1Password is the password manager and SSH agent.
{ host, ... }:
{
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ host.user ];
  };

  # Session-wide, so GDM hands it to GUI apps too (VS Code's git, ...).
  # profiles/work/home.nix sets the same for shells.
  environment.sessionVariables.SSH_AUTH_SOCK = "$HOME/.1password/agent.sock";
}
