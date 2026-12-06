# sops-nix for system secrets, decrypted with the host's SSH key.
# Add the host to .sops.yaml first: `ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub`
{ host, lib, ... }:
let
  secretsFile = ../../secrets/hosts/${host.name}.yaml;
in
{
  sops = {
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    defaultSopsFile = lib.mkIf (builtins.pathExists secretsFile) secretsFile;
  };

  # sshd mainly creates the host key sops decrypts with; it isn't reachable
  # from outside unless a host opens the port.
  services.openssh = {
    enable = lib.mkDefault true;
    openFirewall = lib.mkDefault false;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
