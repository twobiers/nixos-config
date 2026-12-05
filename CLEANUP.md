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
- [ ] packages step (2026-12-05):
      `~/.config/systemd/user/proton-pass-ssh-agent.service.pre-hm`,
      `~/.config/systemd/user/proton-pass-ssh-agent-resume.service.pre-hm`
      (never fired: user units can't hook suspend.target),
      `~/.config/mise/config.toml.pre-hm` (tools now in
      `~/.config/mise/conf.d/50-home-manager.toml`)
- [ ] desktop step (2026-12-05): `~/.config/pipewire/pipewire.conf.pre-hm`
      (outdated full copy; replaced by a drop-in),
      `~/.config/wireplumber/{main,bluetooth}.lua.d.pre-hm` (Lua, ignored by
      WirePlumber 0.5), `~/.config/systemd/user/easyeffects.service.pre-hm`
- [ ] VS Code + opencode step (2026-12-05): `~/.config/vscode-baseline.pre-hm/`,
      `~/.scripts/vscode-sync.pre-hm`, `~/.scripts/opencode.pre-hm` (old
      wrapper), `~/.config/opencode/*.pre-hm` (config, agents, plugins),
      `~/.config/Code/User/settings.json.pre-hm` (before dropping the two
      broken keys `"typescript."` and `"[javascript][typescript]"`)
- [ ] agent skills (2026-12-05): `~/.agents/skills.pre-hm/`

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
  ~/.scripts/git-*.pre-hm ~/.config/systemd/user/proton-pass-ssh-agent*.pre-hm \
  ~/.config/mise/config.toml.pre-hm ~/.config/pipewire/pipewire.conf.pre-hm \
  ~/.config/wireplumber/*.lua.d.pre-hm ~/.config/systemd/user/easyeffects.service.pre-hm \
  ~/.config/vscode-baseline.pre-hm ~/.scripts/{vscode-sync,opencode}.pre-hm \
  ~/.config/opencode/*.pre-hm ~/.config/Code/User/settings.json.pre-hm \
  ~/.agents/skills.pre-hm
```

`vscode-sync` also leaves `settings.json.bak-*` / `keybindings.json.bak-*` in
`~/.config/Code/User/` whenever a switch changes them; prune now and then.

Home Manager itself backs up with the suffix `.hm-backup` (`just switch`);
check for those after each migration step:
`find ~ -maxdepth 4 -name '*.hm-backup'`.

## Old data

- [ ] `~/.local/state/machine-setup/`: state of chezmoi's old apt reconciler.
- [ ] Old mise runtime versions (several go/node/python/uv installs):
      `mise prune` removes everything no longer referenced.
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
- [ ] `~/.local/bin/pass-cli`: Proton's installer copy (2.1.2); Nix provides
      2.7.1 and the SSH agent runs from it.
- [ ] `~/.opencode/`: opencode's self-installer (2.0.22, plus its own
      `opencode.json` that opencode still reads as a second config source).
      Nix provides 2.4.1. Check `opencode debug config` lists only
      `~/.config/opencode` afterwards.

```sh
rm -rf ~/.local/kitty.app ~/.local/bin/zellij.pre-hm ~/.local/bin/pass-cli ~/.opencode
```

## Superseded binaries (need sudo)

These come before `~/.nix-profile/bin` in PATH on some shells and shadow the
Nix versions.

- [ ] `/usr/local/bin/yq` (Nix: `yq-go`)

```sh
sudo rm /usr/local/bin/yq
```

(`/usr/local/bin/sops` stays: kept as a hand-installed tool by choice; the
repo's devShell has its own.)

## Not managed yet

- [ ] `~/.scripts/`: still on PATH. Holds scripts chezmoi never managed
      (`auth-ihbr-cluster{,.ps1}`, `git-editor`, `prox/`, `start-sway.sh`)
      plus `sync-spotify.sh` (chezmoi).
      Sort out: keep, move into modules, or delete.
- [ ] `~/.local/bin/keyhint`: not in nixpkgs; package it in `pkgs/` or keep.

## Packages installed twice (apt + Nix)

No longer in any package list; the Nix versions are first in PATH. apt will
say if something still depends on them.

- [ ] `git`, `fzf`, `zoxide`, `jq`, `gh`
- [ ] `mise` and its apt repo (Nix's mise is in use)
- [ ] `easyeffects` (the service runs Nix's 8.3.2 now)
- [ ] `ghostty` (no longer used) and its config `~/.config/ghostty/`

```sh
sudo apt-get remove fzf zoxide jq gh mise easyeffects ghostty   # git: only if nothing system-side needs it
rm -rf ~/.config/ghostty
sudo rm /etc/apt/sources.list.d/mise.list /etc/apt/keyrings/mise.gpg
```

## Optional

- [ ] Make Nix's zsh the login shell, then re-enable fzf-tab's compiled
      module in `modules/home/shell/default.nix` (`fzfTab`):
      `echo ~/.nix-profile/bin/zsh | sudo tee -a /etc/shells && chsh -s ~/.nix-profile/bin/zsh`
