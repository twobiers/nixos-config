{ host, lib, ... }:
{
  # SSH keys (and git signing) come from Proton Pass's agent; headless
  # machines get the CLI only.
  my.protonPass = {
    enable = lib.mkDefault true;
    sshAgent.enable = lib.mkDefault (host.formFactor != "headless");
  };

  # Only takes effect where Brave is enabled.
  my.desktop.brave.extensions = [ "ghmbeldphafepmbegfdlkpapadhbakde" ]; # Proton Pass

  # DMS's built-in Blue theme (Amber at work). Set again on every switch, so a
  # theme picked in the UI only lasts until then.
  my.desktop.dms.settings.currentThemeName = lib.mkDefault "blue";

  # Minecraft and friends (modules/home/games.nix), wherever there's a screen.
  my.games.enable = lib.mkDefault (host.formFactor != "headless");

  my.git = {
    name = lib.mkDefault "twobiers";
    email = lib.mkDefault "22715034+twobiers@users.noreply.github.com";
    signingKey = lib.mkDefault "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPfB6/nY629IGXurXkuYYdxduncOUwoyAgsBRoWHAlHB tobi@pop-os";
  };
}
