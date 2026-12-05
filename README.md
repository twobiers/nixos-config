# nixconfig

NixOS + Home Manager + sops-nix, as one flake. Right now it manages the user
environment on Ubuntu with standalone Home Manager. NixOS hosts can be added
later with the same modules.

## Layout

```
flake.nix            inputs (nixos-26.11, home-manager, sops-nix) and outputs
hosts/default.nix    host registry: system, user, context, form factor, nixos?
hosts/<name>/        per-host config: home.nix (+ default.nix, hardware.nix on NixOS)
profiles/<name>/     bundles mixed into hosts: personal | work, desktop | laptop | headless
modules/home/        reusable Home Manager modules, each behind a `my.<feature>` option
modules/nixos/       reusable NixOS modules
lib/                 turns the registry into homeConfigurations / nixosConfigurations
overlays/ pkgs/      own packages, overrides, `pkgs.unstable.*`
secrets/             sops-encrypted files; recipients in .sops.yaml
```

A host gets its modules from three layers. Later layers win:

1. `modules/*`: what features exist (off unless enabled)
2. `profiles/<context>` + `profiles/<formFactor>`: defaults via `lib.mkDefault`
3. `hosts/<name>`: final say for that machine

## First run (Ubuntu, standalone Home Manager)

```sh
nix develop            # or: direnv allow
just switch            # = nh home switch . -- -b hm-backup
```

`nh` picks `homeConfigurations."$USER@$(hostname)"`. Files that already exist
and would be overwritten are moved to `*.hm-backup` instead.

Make sure your shell puts `~/.nix-profile/bin` on PATH and sources
`~/.nix-profile/etc/profile.d/hm-session-vars.sh`. While chezmoi owns your
zshrc, this has to happen there.

## Migrating off chezmoi gradually

Programs that write dotfiles are off by default (`my.shell`, `my.git`,
`my.desktop`). For each tool:

1. Stop chezmoi managing it: `chezmoi forget ~/.gitconfig`, or add it to `.chezmoiignore`
2. Enable it in `hosts/tobi-ubuntu/home.nix` (e.g. `my.git.enable = true;`)
3. `just switch`
4. Once every host uses it, move the enable into a profile

Installing packages (`modules/home/packages.nix`, `my.packages.extra`) writes no
dotfiles, so it works alongside chezmoi from the start.

GUI apps from nixpkgs on Ubuntu need the host's GPU drivers. See
`targets.genericLinux.gpu` in the Home Manager manual before enabling
`my.desktop` here.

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
