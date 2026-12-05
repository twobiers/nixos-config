# Cleanup log

Leftovers from migrating to Nix. Delete once the Nix setup has proven itself;
tick items off (or remove them) as you go.

## GNOME step (2026-12-05)

- [ ] `~/.local/share/gnome-shell/extensions.pre-hm/`: the 7 hand-installed
      extensions now linked from Nix. Delete after logging in again once
      (GNOME Shell only reloads extensions on login).
- [ ] `~/.config/autostart.pre-hm/`: 3 duplicate Nextcloud entries,
      easyeffects (now a service), ulauncher
- [ ] Nextcloud AppImage `~/Applications/Nextcloud-*.AppImage` (Nix runs 35.0.3;
      it migrated `~/.config/Nextcloud`, so the old AppImage shouldn't be started again)
- [ ] vicinae from `/usr/local` (Nix runs it now)
- [ ] ulauncher (replaced by vicinae) and its config
- [ ] zellij config was a Home Manager link and is gone; `~/.local/bin/zellij*` if still there
- [ ] Old configs of tools no longer used: `~/.config/{sway,waybar,fish,VSCodium,tiling-assistant,ulauncher,powershell}`

```sh
rm -rf ~/.local/share/gnome-shell/extensions.pre-hm ~/.config/autostart.pre-hm \
  ~/Applications/Nextcloud-*.AppImage ~/.local/bin/zellij* \
  ~/.config/{sway,waybar,fish,VSCodium,tiling-assistant,ulauncher,powershell}
sudo rm -rf /usr/local/bin/vicinae /usr/local/lib/vicinae /usr/local/lib/systemd/user/vicinae.service \
  /usr/local/share/applications/vicinae*.desktop
sudo apt-get remove ulauncher
```
