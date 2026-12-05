# Reusable Home Manager modules. Each feature lives behind a `my.<feature>`
# option so hosts and profiles decide what is on, and migration away from
# chezmoi can happen one tool at a time.
{
  imports = [
    ./core.nix
    ./packages.nix
    ./secrets.nix
    ./shell
    ./git.nix
    ./ssh.nix
    ./desktop.nix
    ./fonts.nix
    ./kitty
    ./nano.nix
    ./kubernetes
  ];
}
