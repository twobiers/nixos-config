# nixconfig

NixOS + Home Manager + sops-nix, as one flake. It manages Ubuntu machines
with standalone Home Manager and NixOS machines (Home Manager as a NixOS
module), from the same modules. Machines being moved here, and leftovers to
clean up afterwards, are tracked in `MIGRATIONS.md`.

## Layout

```
flake.nix            inputs (nixos-26.11, nixos-unstable, home-manager, sops-nix,
                     niri, a few non-flake sources) and outputs
hosts/default.nix    host registry: system, user, context, form factor, nixos?
hosts/<name>/        per-host config: home.nix (+ default.nix, hardware.nix on NixOS)
profiles/<name>/     bundles mixed into hosts: personal | work, desktop | laptop | headless
modules/home/        reusable Home Manager modules, each behind a `my.<feature>` option
modules/nixos/       reusable NixOS modules
lib/                 turns the registry into homeConfigurations / nixosConfigurations
overlays/ pkgs/      own packages, overrides, `pkgs.unstable.*`
secrets/             sops-encrypted: common.yaml (all), personal|work.yaml (by
                     context), hosts/<name>.yaml (system), work/ (whole files);
                     recipients in .sops.yaml
```

A host gets its modules from three layers. Later layers win:

1. `modules/*`: what features exist (off unless enabled)
2. `profiles/<context>` + `profiles/<formFactor>`: defaults via `lib.mkDefault`
3. `hosts/<name>`: final say for that machine

## First run (Ubuntu, standalone Home Manager)

```sh
nix develop            # or: direnv allow
just switch            # = nh home switch . -b hm-backup
```

`nh` picks `homeConfigurations."$USER@$(hostname)"`. Files that already exist
and would be overwritten are moved to `*.hm-backup` instead.

On NixOS, `just switch` runs `nh os switch .` (`nixosConfigurations."$(hostname)"`).
Moving an existing machine over: see the cut-over steps in `MIGRATIONS.md`.

This repo is public: anything naming internal infrastructure goes into
`secrets/`, and since sops doesn't encrypt key names or the paths in Nix,
those stay neutral too.

## Migrating off chezmoi gradually

Nix is the default; chezmoi only keeps what has not moved yet. Already moved:
git (+ helper commands), ssh, zsh (+ starship, fzf, zoxide, direnv), kitty,
micro, ripgrep, mise (+ global runtimes), pass-cli + SSH agent, devenv, GNOME prefs (dconf), PipeWire/WirePlumber
tweaks, easyeffects, VS Code settings baseline (merged by `vscode-sync`
on switch) + extensions (`vscode-extensions-sync`), opencode (config rendered by sops), agent skills (`~/.agents/skills`), sqlite/testcontainers settings, fonts,
nano, the CLI tools that used to be chezmoi externals.

To move the next tool:

1. Write or enable the module here, then `just switch` (existing files are
   kept as `*.hm-backup`)
2. Delete it from the chezmoi repo (`git rm` in `chezmoi cd`), and check
   `.chezmoiremove.tmpl` / `.chezmoiignore` for entries that point at it

GUI apps from nixpkgs on Ubuntu use the host's GPU drivers through Home
Manager's `targets.genericLinux.gpu` (on by default there). It needs a
one-time root step after the first switch, and again when the driver changes:
`sudo $(command -v non-nixos-gpu-setup)`.

## Ubuntu system packages

Things Home Manager can't provide (login shell, rootless podman's setuid
helpers, plugins of apt-installed apps) are listed in
`ubuntu/apt-packages.txt`. `just apt` installs whatever is missing.

On machines that stay at home, `just resolved` installs
`ubuntu/resolved/homelab.conf`: a systemd-resolved drop-in that sends
`*.internal` and `*.homelab.twobiers.com` to Blocky (192.168.178.87), also while
Proton VPN is connected.

## Secrets (sops-nix)

1. Create or choose an age identity at `~/.config/sops/age/keys.txt`
   (`age-keygen -o ~/.config/sops/age/keys.txt`)
2. Put its public key (`age-keygen -y ~/.config/sops/age/keys.txt`) in `.sops.yaml`
3. `just secrets personal` creates `secrets/personal.yaml`
4. Declare secrets in Nix, e.g. `sops.secrets."ssh/config".path = ...;`

Each context has its own file (`secrets/personal.yaml`, `secrets/work.yaml`).
NixOS hosts decrypt `secrets/hosts/<name>.yaml` with their SSH host key. Add
that key to `.sops.yaml` with `ssh-to-age`. Nothing is wired up until the file
exists, so the config builds without secrets.

## Adding a host

1. Add an entry to `hosts/default.nix`
2. Create `hosts/<name>/home.nix`. For NixOS, also create `default.nix`, and
   `hardware.nix` from `nixos-generate-config`. Copy `hosts/sandbox-vm` as a start.
3. `just check`

`sandbox-vm` is a NixOS work-laptop you can boot with `just vm` to try NixOS
without touching this machine.
