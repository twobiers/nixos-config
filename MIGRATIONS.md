# Migrations

Machines and setups being moved into this repo: what was decided, how far it
is, what is left, and the leftovers to delete once the Nix setup has proven
itself. Tick items off (or remove them) as you go.

## Ubuntu desktop: chezmoi → Nix

### Cleanup after the GNOME step (2026-12-05)

- [ ] `~/.local/share/gnome-shell/extensions.pre-hm/`: the 7 hand-installed
      extensions now linked from Nix. Delete after logging in again once
      (GNOME Shell only reloads extensions on login).
- [ ] `~/.config/autostart.pre-hm/`: 3 duplicate Nextcloud entries,
      easyeffects (now a service), ulauncher
- [ ] Nextcloud AppImage `~/Applications/Nextcloud-*.AppImage` (Nix runs 35.0.3;
      it migrated `~/.config/Nextcloud`, so the old AppImage shouldn't be started again)
- [ ] apt package `nextcloud-desktop` (2026-12-06: it ran next to the Nix client,
      started from `~/.config/autostart/Nextcloud.desktop`, which Nextcloud
      rewrites while `launchOnSystemStartup=true` in `~/.config/Nextcloud/nextcloud.cfg`;
      both set to off/removed, the package itself is still installed)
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
sudo apt-get remove ulauncher nextcloud-desktop
```


## Work laptop `tobi-procyde-fw13` (started 2026-12-06)

Framework 13 (AMD, MediaTek MT7925 Wi-Fi/Bluetooth), NixOS. Until now built
from the company repo `PROCYDE/procyde-nixos`, branch `tobi-config`.

### Decisions

- **Full transfer**, no flake input on the company repo. Its modules become
  `my.*` modules here; the host is removed from the company repo once this has
  run for a while (the other machine there stays).
- **No company data in plain text**: this repo is public. Internal hosts,
  cluster endpoints and CAs, customer names, rack environments, the wallpaper
  and the WorkAdventure entry go through sops, as runtime files.
- **Password manager by context**: work = 1Password (`profiles/work`),
  personal = Proton Pass (`profiles/personal`).
- **Hardware shared with the Ubuntu desktop** (FiiO K5 Pro, Jabra, Logitech
  C920) is described once in the Home Manager audio module; hosts only order
  and extend it. Noise suppression (RNNoise) only on NixOS: the plugin is
  loaded into the system's PipeWire, which on Ubuntu would mix Nix' and
  Ubuntu's C libraries.
- **vicinae** from its upstream flake (prebuilt package + its cachix cache),
  for all hosts.
- System `stateVersion` and Home Manager `stateVersion` stay `26.05`.

### Phases

| # | Phase | State |
|---|---|---|
| 1 | Host registry entry, `hosts/tobi-procyde-fw13/`, hardware config | done |
| 2 | System modules: desktop, Firefox, Proton VPN, virtualisation, Framework fixes, YubiKey/TPM2/fingerprint, 1Password | done, not built yet |
| 3 | Shared audio module (devices, priority, RNNoise, hidden nodes) | done, not tested on the laptop |
| 4 | User level: vicinae, Brave, autostart, GNOME on NixOS, Kubernetes tools, opencode memory limit, VS Code extensions, apps | done, not built yet |
| 5 | Company data through sops: `/etc/hosts` entries, `hostenv` environments, kubeconfigs, wallpaper, WorkAdventure | done; system secrets still need the laptop's host key |
| 6 | Cut-over on the laptop | open |

### Where things went

| Company repo | Here |
|---|---|
| `base.nix`, `locale.nix` | `modules/nixos/core.nix` (boot loader + boot counting, keyboard, `nh clean` instead of `nix.gc`) |
| `desktop.nix`, `audio.nix` (system part) | `modules/nixos/desktop.nix`; 1Password → `profiles/work/nixos.nix` |
| `audio.nix` (devices, RNNoise, priority) | `modules/home/desktop/audio` + `hosts/tobi-procyde-fw13/home.nix` |
| `bluetooth.nix`, MT7925 / udev / kernel tweaks | `modules/nixos/hardware/framework-13.nix` |
| `yubikey.nix`, `tpm2.nix`, `fingerprint-scanner.nix` | `modules/nixos/hardware/{yubikey,tpm2,fingerprint}.nix` |
| `podman.nix`, `docker.nix`, `virt-manager.nix` | `modules/nixos/virtualisation.nix` (podman's `docker-cli` mode dropped: unused next to real Docker) |
| `firefox.nix` + vicinae policy | `modules/nixos/firefox.nix` |
| Proton VPN (host) | `modules/nixos/protonvpn.nix` |
| `direnv.nix` | dropped: the Home Manager shell module has it |
| `kubernetes.nix` tools | `modules/home/kubernetes` (kubeconfigs: phase 5) |
| `opencode.nix` | `my.opencode.memoryMax` |
| `home/brave.nix`, `home/autostart.nix` | `modules/home/desktop/{brave,autostart}.nix` |
| `gnome-ubuntu.nix`, `dconf_gnome.nix`, user dconf | `modules/home/desktop/gnome.nix` |
| `home/users/tobi` VS Code | `my.vscode` (+ `extraExtensions` in `profiles/work`) |
| package lists | `modules/nixos/core.nix` (distro basics), `profiles/work/home.nix`, host |
| overlays: Element icon, kubectl-view-secret completions | `overlays/default.nix` |
| krr / prometrix packages | dropped: nixpkgs has krr 1.28.0 |
| `host-env.nix` | `modules/nixos/hostenv.nix`: all environments in one encrypted file (`[name]` sections), plus an always-on static hosts file for dnsmasq |
| `mutable-hosts.nix` | `modules/nixos/mutable-hosts.nix` |
| `kubernetes.nix` kubeconfigs | one encrypted bundle (`secrets/work.yaml`), split at runtime into `~/.kube/oidc@<cluster>.yaml` by `my.kubernetes.kubeconfigBundles` |
| wallpaper, WorkAdventure entry | `profiles/work/home.nix` (sops; the entry is a template, only URL and window class are secret) |

### Where the company data is

Nothing readable in this repo names company infrastructure; keep it that way
(file names and sops key names are not encrypted either).

| Data | Secret | Ends up at |
|---|---|---|
| `hostenv` environments | `secrets/hosts/tobi-procyde-fw13.yaml`: `hostenv/environments` | `/run/secrets/hostenv/environments` (root:wheel 0440) |
| static hosts entries | `secrets/hosts/tobi-procyde-fw13.yaml`: `hosts/static` | `/run/secrets/hosts/static` (dnsmasq) |
| kubeconfigs (bundle) | `secrets/work.yaml`: `kube/procyde` | split into `~/.kube/oidc@<cluster>.yaml` (0600) by the `kubeconfig-split` user service |
| WorkAdventure URL, window class | `secrets/work.yaml`: `workadventure/*` | `~/.local/share/applications/workadventure.desktop` |
| wallpaper | `secrets/work/wallpaper` (binary) | `~/.local/share/backgrounds/work.png` |

### Behaviour that changes on the laptop

- Keyboard on console and GDM: `de` `nodeadkeys` (as in GNOME) instead of `de`.
- Priority now also applies to the noise-suppressed sources (the old rules
  were ALSA rules, which can't match filter nodes), so the default mic may
  differ.
- Hidden audio nodes use `update-props`, the form WirePlumber 0.5 documents;
  the HDMI outputs may now really disappear.
- PipeWire clock drop-in (48 kHz, large buffers, ~40 ms) applies here too.
- EasyEffects runs as a user service.
- 1Password autostarts with `--silent`.
- GNOME's own SSH agent (gcr) is off, so GUI apps really get 1Password's
  agent (before, gcr overrode `SSH_AUTH_SOCK` in the user session).
- sshd still runs (it creates the host key for sops) but port 22 is closed.
- vicinae's input server (reads all keyboard input) is only executable by the
  `vicinae-input` group, which holds only the desktop user.
- DNS: dnsmasq now forwards to the servers NetworkManager gets (DHCP, VPN)
  instead of fixed 1.1.1.1/9.9.9.9, so internal names behind a VPN resolve.
  Fixed fallbacks: `my.hostenv.fallbackServers`.
- YubiKey (U2F) replaces the password only for login, GDM/lock screen, sudo
  and polkit; before, it worked for every PAM service (su, sshd, ...).
- Proton VPN: reverse-path filter `loose` instead of off. If WireGuard
  connections break, set `networking.firewall.checkReversePath = false`.
- Nextcloud no longer starts on the work laptop (personal context only;
  `my.desktop.apps.nextcloud.enable` to turn it back on).
- `/etc/zshrc` no longer runs compinit; Home Manager's zsh config does.
- The `~/.kube/oidc@<cluster>.yaml` files keep their names, but are now
  regular files written by the `kubeconfig-split` user service after sops-nix
  (instead of Home Manager links copied by an activation script). A cluster
  removed from the bundle loses its file on the next switch.
- The static hosts entries come from dnsmasq. `/etc/hosts` is mutable and was
  seeded with the same entries earlier; they can be removed from there.
- No hand-written `code.desktop` / `kitty.desktop`: `useUserPackages` should
  make the icons resolvable.

### To check on the laptop (phase 6)

- `resolvectl`/`dig` an internal name with and without VPN; `cat
  /etc/dnsmasq-resolv.conf` should list the network's DNS servers.
- `sudo -k; sudo true` and the lock screen with the YubiKey; `su` asks for
  the password only.
- `wpctl status` / `pw-dump`: set `noiseSuppression.target` for `c920` and
  `internal-mic` (`hosts/tobi-procyde-fw13/home.nix`) to their exact mic node
  names; until then every switch warns, and the filtered sources record from
  the default source. Then check that the expected mic is the default.
- Dock icons for VS Code and kitty.
- vicinae paste (input server) and the Firefox/Brave integration.
- YubiKey for sudo/login, fingerprint enrolment still there, Bluetooth after
  suspend.

### Ubuntu hosts

- [ ] Let each Ubuntu machine use vicinae's binary cache. vicinae now comes
      from its upstream flake, which Hydra doesn't build; the flake's own
      `nixConfig` is ignored because only root is a trusted Nix user there.
      Without this, `just switch` compiles vicinae (and whisper-cpp) locally.
      Run once, before the next switch:

```sh
printf 'extra-substituters = https://vicinae.cachix.org\nextra-trusted-public-keys = vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc=\n' \
  | sudo tee -a /etc/nix/nix.conf
sudo systemctl restart nix-daemon
```

### Cut-over

1. Secrets:
   - Add the laptop's host key to `.sops.yaml`
     (`ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub`, as
     `&host_tobi-procyde-fw13`, in the `secrets/hosts/` rule), then
     `sops updatekeys secrets/hosts/tobi-procyde-fw13.yaml`. Without it the
     system secrets (dnsmasq hosts, `hostenv`) fail to decrypt on activation.
   - Copy the user age key to `~/.config/sops/age/keys.txt` on the laptop
     (mode 0600) for the Home Manager secrets.
2. Build and compare: `nh os build .` then
   `nvd diff /run/current-system result`.
3. `sudo nixos-rebuild test --flake .#tobi-procyde-fw13` (no boot entry; a
   reboot returns to the old system).
4. `nh os switch .`, reboot, run the checks above.
5. Remove what chezmoi still manages on the laptop (kubeconfigs, VS Code
   `settings.json`, shell), see the chezmoi section in `README.md`.
6. After a while: remove the host from the company repo.

## niri + DMS (trying it out, started 2026-12-06)

A second session next to GNOME on all hosts: `modules/home/desktop/{niri,dms}.nix`,
`modules/nixos/desktop.nix`, the duxlabs PPA on Ubuntu.

- [ ] niri runs from git (flake input `niri`, PPA `niri-git`) for the
      Super-tap bind. Once a niri release after 26.04 is in nixpkgs and the
      PPA's `niri`: drop the input and its overlay line, go back to `niri` in
      `ubuntu/apt-packages.txt` (`sudo apt install niri` replaces niri-git).
- [x] Quick Capture was installed through DMS before; its git cache
      `~/.config/dms/plugins/.repos/` can go once nothing else uses it.
- [ ] Keep niri or drop it: if it stays, decide whether GNOME stays as a
      fallback session.
