# Always on: the bare minimum every Home Manager setup needs.
{ host, ... }:
{
  home = {
    username = host.user;
    homeDirectory = "/home/${host.user}";
  };

  programs.home-manager.enable = true;

  xdg.enable = true;

  # Home Manager on another distro (XDG data dirs, locale archive, GPU, ...).
  targets.genericLinux.enable = !host.nixos;

  # Restart changed user services on switch instead of asking.
  systemd.user.startServices = "sd-switch";

  news.display = "silent";
}
