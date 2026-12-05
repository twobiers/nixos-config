"""Merge a VS Code baseline into the live user config.

settings.json: baseline keys win on conflict (recursively for objects); keys
that only exist locally are kept, so changes made in VS Code's UI survive.

keybindings.json: local bindings are kept and the baseline's are appended
after them; later entries win in VS Code, so the baseline still takes
precedence where both bind the same key.

Usage: vscode-sync BASELINE_DIR TARGET_DIR [--dry-run]
"""

import json
import re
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
    return re.sub(r",(\s*[}\]])", r"\1", "".join(out))


def load_jsonc(path: Path, empty):
    if not path.exists():
        return empty
    text = strip_jsonc(path.read_text()).strip()
    return json.loads(text) if text else empty


def merge_settings(base, local):
    if isinstance(base, dict) and isinstance(local, dict):
        out = dict(local)
        for k, v in base.items():
            out[k] = merge_settings(v, out[k]) if k in out else v
        return out
    return base


def merge_keybindings(base: list, local: list) -> list:
    return [b for b in local if b not in base] + base


def sync(name: str, merge, empty, baseline: Path, target: Path, dry: bool) -> None:
    live = target / name
    merged = merge(load_jsonc(baseline / name, empty), load_jsonc(live, empty))
    new = json.dumps(merged, indent=4, ensure_ascii=False) + "\n"
    if live.exists() and live.read_text() == new:
        print(f"vscode-sync: {name} up to date")
        return
    if dry:
        print(f"vscode-sync: {name} would be updated")
        return
    if live.exists():
        shutil.copy2(live, live.with_name(f"{name}.bak-{time.strftime('%Y%m%d-%H%M%S')}"))
    live.parent.mkdir(parents=True, exist_ok=True)
    live.write_text(new)
    print(f"vscode-sync: {name} updated (previous version backed up)")


def main() -> None:
    args = [a for a in sys.argv[1:] if a != "--dry-run"]
    if len(args) != 2:
        sys.exit(__doc__)
    baseline, target = map(Path, args)
    dry = "--dry-run" in sys.argv
    sync("settings.json", merge_settings, {}, baseline, target, dry)
    sync("keybindings.json", merge_keybindings, [], baseline, target, dry)


if __name__ == "__main__":
    main()
