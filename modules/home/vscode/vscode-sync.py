"""Merge a VS Code baseline into the live user config.

settings.json: baseline keys win on conflict (recursively for objects); keys
that only exist locally are kept, so changes made in VS Code's UI survive.

keybindings.json: local bindings are kept and the baseline's are appended
after them; later entries win in VS Code, so the baseline still takes
precedence where both bind the same key.

Backups: before a change the live file is copied to <name>.bak-<time>; the
newest few are kept. Comments in the live file don't survive a rewrite.

Removal: the last applied baseline is kept in STATE_DIR. A setting or
keybinding that was in it but is no longer in the baseline is removed from
the live file, unless it was changed locally since (then it is yours).
The first run has no previous baseline and removes nothing.

Usage: vscode-sync BASELINE_DIR TARGET_DIR STATE_DIR [--dry-run]
"""

import json
import shutil
import sys
import time
from pathlib import Path


def strip_jsonc(text: str) -> str:
    # VS Code files are JSONC: drop // and /* */ comments (not inside
    # strings), then trailing commas.
    out = []
    i, n = 0, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1])
                i += 2
                continue
            if c == '"':
                in_str = False
            i += 1
        elif c == '"':
            in_str = True
            out.append(c)
            i += 1
        elif text.startswith("//", i):
            i = text.find("\n", i)
            if i == -1:
                break
        elif text.startswith("/*", i):
            i = text.find("*/", i)
            if i == -1:
                break
            i += 2
        else:
            out.append(c)
            i += 1
    return drop_trailing_commas("".join(out))


def drop_trailing_commas(text: str) -> str:
    # A comma followed only by whitespace and } or ] (outside strings).
    out = []
    i, n = 0, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1])
                i += 2
                continue
            if c == '"':
                in_str = False
        elif c == '"':
            in_str = True
            out.append(c)
        elif c == ",":
            j = i + 1
            while j < n and text[j] in " \t\r\n":
                j += 1
            if j >= n or text[j] not in "}]":
                out.append(c)
        else:
            out.append(c)
        i += 1
    return "".join(out)


def load_jsonc(path: Path, empty):
    if not path.exists():
        return empty
    text = strip_jsonc(path.read_text()).strip()
    return json.loads(text) if text else empty


def prune_settings(prev, base, local):
    # Drop keys the previous baseline set and the current one no longer has,
    # as long as the live value is still the previous baseline's.
    if not (isinstance(prev, dict) and isinstance(local, dict)):
        return local
    out = dict(local)
    for k, v in prev.items():
        if k not in out:
            continue
        if not isinstance(base, dict) or k not in base:
            if out[k] == v:
                del out[k]
        elif isinstance(v, dict) and isinstance(base[k], dict):
            out[k] = prune_settings(v, base[k], out[k])
            if out[k] == {} and base[k] == {}:
                del out[k]
    return out


def prune_keybindings(prev: list, base: list, local: list) -> list:
    dropped = [b for b in prev if b not in base]
    return [b for b in local if b not in dropped]


def merge_settings(base, local):
    if isinstance(base, dict) and isinstance(local, dict):
        out = dict(local)
        for k, v in base.items():
            out[k] = merge_settings(v, out[k]) if k in out else v
        return out
    return base


def merge_keybindings(base: list, local: list) -> list:
    return [b for b in local if b not in base] + base


KEEP_BACKUPS = 5


def sync(name: str, prune, merge, empty, baseline: Path, target: Path, state: Path, dry: bool) -> None:
    live = target / name
    base = load_jsonc(baseline / name, empty)
    prev = load_jsonc(state / name, empty)
    try:
        current = load_jsonc(live, empty)
    except json.JSONDecodeError as e:
        # A typo in the live file must not abort the whole switch.
        print(f"vscode-sync: {live} is not valid JSON ({e}); left untouched", file=sys.stderr)
        return
    merged = merge(base, prune(prev, base, current))
    new = json.dumps(merged, indent=4, ensure_ascii=False) + "\n"
    if live.exists() and live.read_text() == new:
        print(f"vscode-sync: {name} up to date")
        save_state(state / name, base, dry)
        return
    if dry:
        print(f"vscode-sync: {name} would be updated")
        return
    if live.exists():
        shutil.copy2(live, live.with_name(f"{name}.bak-{time.strftime('%Y%m%d-%H%M%S')}"))
        for old in sorted(target.glob(f"{name}.bak-*"))[:-KEEP_BACKUPS]:
            old.unlink()
    live.parent.mkdir(parents=True, exist_ok=True)
    live.write_text(new)
    print(f"vscode-sync: {name} updated (previous version backed up)")
    save_state(state / name, base, dry)


def save_state(path: Path, base, dry: bool) -> None:
    if dry:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(base, indent=4, ensure_ascii=False) + "\n")


def main() -> None:
    args = [a for a in sys.argv[1:] if a != "--dry-run"]
    if len(args) != 3:
        sys.exit(__doc__)
    baseline, target, state = map(Path, args)
    dry = "--dry-run" in sys.argv
    sync("settings.json", prune_settings, merge_settings, {}, baseline, target, state, dry)
    sync("keybindings.json", prune_keybindings, merge_keybindings, [], baseline, target, state, dry)


if __name__ == "__main__":
    main()
