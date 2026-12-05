# Cleanup log

Leftovers from migrating off chezmoi. Delete once the Nix setup has proven
itself; tick items off (or remove them) as you go. Add a section per migration
step.

## Backups of files Home Manager replaced (`*.pre-hm`)

Restore one by moving it back and removing the module that owns the path.

- [ ] `~/.gitconfig.pre-hm`: git (2026-12-05)
- [ ] `~/.gitignore.pre-hm`: git
- [ ] `~/.config/git/author-procyde.inc.pre-hm`: git (now sops)
- [ ] `~/.config/git/author-jupiter.inc.pre-hm`: git (now sops)
- [ ] `~/.ssh/allowed_signers.pre-hm`: git (now sops)
- [ ] `~/.nanorc.pre-hm`: externals (old file was broken anyway)
- [ ] `~/.zshrc.pre-hm`: shell (2026-12-05)
- [ ] `~/.zshenv.pre-hm`: shell
- [ ] `~/.zprofile.pre-hm`: shell
- [ ] `~/.fzf.zsh.pre-hm`: shell
- [ ] `~/.config/starship.toml.pre-hm`: shell
- [ ] `~/.config/zsh.pre-hm/`: shell (old `rc.d/` tree)
- [ ] `~/.config/kitty.pre-hm/`: kitty (2026-12-05; incl. 3 unused themes)
- [ ] `~/.local/share/applications/kitty.desktop.pre-hm`,
      `~/.local/share/applications/kitty-open.desktop.pre-hm`: kitty installer's
      launchers (now from `~/.nix-profile/share/applications`)
- [ ] `~/.ssh/config.pre-hm`, `~/.ssh/config.private.pre-hm`: ssh (2026-12-05;
      host list now in `secrets/personal.yaml`)
- [ ] `~/.ssh/askpass.pre-hm`, `~/.ssh/askpass.allow.pre-hm`: ssh (work-only
      now, in `secrets/work.yaml`; unused on personal machines)
- [ ] simple dotfiles (2026-12-05): `~/.sqliterc.pre-hm`,
      `~/.config/micro/settings.json.pre-hm`,
      `~/.config/micro/colorschemes/github-dark.micro.pre-hm`,
      `~/.config/zellij/config.kdl.pre-hm`, `~/.config/keyhint/spotify.toml.pre-hm`,
      `~/.config/xdg-terminals.list.pre-hm`,
      `~/.local/share/nautilus-python/extensions/open-in-kitty.py.pre-hm`,
      `~/.scripts/git-{aliases,fzf-branch,fzf-checkout}.pre-hm`

```sh
rm -rf ~/.gitconfig.pre-hm ~/.gitignore.pre-hm ~/.config/git/*.pre-hm \
  ~/.ssh/allowed_signers.pre-hm ~/.nanorc.pre-hm ~/.zshrc.pre-hm \
  ~/.zshenv.pre-hm ~/.zprofile.pre-hm ~/.fzf.zsh.pre-hm \
  ~/.config/starship.toml.pre-hm ~/.config/zsh.pre-hm \
  ~/.config/kitty.pre-hm ~/.local/share/applications/kitty*.desktop.pre-hm \
  ~/.ssh/config.pre-hm ~/.ssh/config.private.pre-hm ~/.ssh/askpass.pre-hm \
  ~/.ssh/askpass.allow.pre-hm ~/.sqliterc.pre-hm \
  ~/.config/micro/settings.json.pre-hm ~/.config/micro/colorschemes/*.pre-hm \
  ~/.config/zellij/config.kdl.pre-hm ~/.config/keyhint/spotify.toml.pre-hm \
  ~/.config/xdg-terminals.list.pre-hm \
  ~/.local/share/nautilus-python/extensions/open-in-kitty.py.pre-hm \
  ~/.scripts/git-*.pre-hm
```

Home Manager itself backs up with the suffix `.hm-backup` (`just switch`);
check for those after each migration step:
`find ~ -maxdepth 4 -name '*.hm-backup'`.

## Old data

- [ ] `~/.zsh_history`: pre-migration history. Everything is in
      `~/.local/state/zsh/history`; terminals still running the old config
      may append here until restarted.
- [ ] `~/.local/share/zsh/site-functions/`: znap completion cache, unused.
- [ ] `~/.config/git/author-github-noreply.inc`,
      `~/.config/git/author-gitlab-noreply.inc`: unreferenced, removed from
      chezmoi.

## Superseded installs

- [ ] `~/.local/kitty.app/`: kitty from the official installer. Delete after
      closing every kitty window started from it (check:
      `pgrep -af kitty.app`).

- [ ] `~/.local/bin/zellij.pre-hm`: manually installed zellij 0.46.1 (Nix has
      0.46.0 until nixpkgs catches up)

```sh
rm -rf ~/.local/kitty.app ~/.local/bin/zellij.pre-hm
```

## Superseded binaries (need sudo)

These come before `~/.nix-profile/bin` in PATH on some shells and shadow the
Nix versions.

- [ ] `/usr/local/bin/yq` (Nix: `yq-go`)
- [ ] `/usr/local/bin/sops` (add `sops` to packages first)

```sh
sudo rm /usr/local/bin/yq /usr/local/bin/sops
```

## Not managed yet

- [ ] `~/.scripts/`: still on PATH. Holds scripts chezmoi never managed
      (`auth-ihbr-cluster{,.ps1}`, `git-editor`, `opencode`, `prox/`,
      `start-sway.sh`) plus `sync-spotify.sh` and `vscode-sync` (chezmoi).
      Sort out: keep, move into modules, or delete.
- [ ] `~/.local/bin/keyhint`: not in nixpkgs; package it in `pkgs/` or keep.

## Packages installed twice (apt + Nix)

Remove from apt once nothing depends on the apt version; also drop them from
chezmoi's `.chezmoidata/packages.yaml`.

- [ ] `git`, `fzf`, `zoxide`, `jq`, `gh` (Nix versions are in use)

## Optional

- [ ] Make Nix's zsh the login shell, then re-enable fzf-tab's compiled
      module in `modules/home/shell/default.nix` (`fzfTab`):
      `echo ~/.nix-profile/bin/zsh | sudo tee -a /etc/shells && chsh -s ~/.nix-profile/bin/zsh`
