{ lib, ... }:
{
  my.git = {
    name = lib.mkDefault "twobiers";
    email = lib.mkDefault "22715034+twobiers@users.noreply.github.com";
    # signingKey = "ssh-ed25519 AAAA...";  # public key, safe to commit
  };
}
