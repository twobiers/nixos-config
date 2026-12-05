{ lib, pkgs, ... }:
{
  my.git = {
    name = lib.mkDefault "twobiers"; # TODO: work identity
    email = lib.mkDefault "22715034+twobiers@users.noreply.github.com"; # TODO: work email
    # signingKey = "ssh-ed25519 AAAA...";
  };

  my.packages.extra = with pkgs; [
    kubectl
    kubernetes-helm
    k9s
  ];
}
