#!/usr/bin/env bash
# Merge the reviewed Transmission 4.1 settings into the user daemon config.
set -euo pipefail

case "${1:---dry-run}" in
  --dry-run|--apply) mode="${1:---dry-run}" ;;
  *) echo "Usage: bash install.sh [--dry-run|--apply]" >&2; exit 2 ;;
esac
[[ $# -le 1 ]] || { echo "Too many arguments" >&2; exit 2; }
root="$(cd -- "$(dirname -- "$0")" && pwd)"
cfg="${TRANSMISSION_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/transmission-daemon}"

if [[ "$mode" == --apply ]]; then
  command -v pgrep >/dev/null || { echo "pgrep is required for the daemon check" >&2; exit 1; }
  if pgrep -u "$(id -u)" -x transmission-da >/dev/null ||
     pgrep -u "$(id -u)" -f '^([^ ]*/)?transmission-daemon([[:space:]]|$)' >/dev/null; then
    echo "Stop your Transmission daemon before applying; no changes made." >&2
    exit 1
  fi
fi

python3 - "$root/settings.json" "$cfg/settings.json" "$mode" <<'PY'
import json
import os
import shutil
import sys
import tempfile
from pathlib import Path

template, target = map(Path, sys.argv[1:3])
apply = sys.argv[3] == "--apply"

def read_object(path):
    value = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(value, dict):
        raise SystemExit(f"JSON object required: {path}")
    return value

if target.is_symlink() or (target.exists() and not target.is_file()):
    raise SystemExit("Refusing to overwrite a symlink or non-regular settings file.")

settings = read_object(template)
old = read_object(target) if target.exists() else {}
# Transmission 4.1 accepts the legacy format; do not merge over managed
# snake_case aliases, which may have different precedence in other versions.
aliases = {key.replace("-", "_") for key in settings if "-" in key}
aliases.update({"cache_size_mib", "seed_ratio_limit", "seed_ratio_limited"})
if aliases.intersection(old) or os.environ.get("TR_SAVE_VERSION_FORMAT") == "5":
    raise SystemExit("New-format managed keys found; review the migration manually.")

merged = dict(old)
merged.update(settings)
merged.setdefault("download-dir", str(Path.home() / "Downloads" / "torrents"))
if not old:
    merged.setdefault("rpc-port", 9091)
    merged.setdefault("rpc-authentication-required", False)

print(f"Target: {target}")
changed = sorted(k for k in merged if k not in old or merged[k] != old[k])
print("Changed keys:", ", ".join(changed) if changed else "none")
if not apply:
    print("Dry run: no files changed.")
    sys.exit(0)
if not changed:
    print("Already up to date.")
    sys.exit(0)

target.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
if target.exists():
    # Keep credentials private even if the original had permissive permissions.
    with tempfile.NamedTemporaryFile(prefix="settings.backup.", suffix=".json",
                                     dir=target.parent, delete=False) as backup:
        with target.open("rb") as source:
            shutil.copyfileobj(source, backup)
        print(f"Backup: {backup.name}")

temp = None
try:
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", prefix=".settings.",
                                     dir=target.parent, delete=False) as handle:
        temp = Path(handle.name)
        os.fchmod(handle.fileno(), 0o600)
        json.dump(merged, handle, indent=2, ensure_ascii=False)
        handle.write("\n")
        handle.flush()
        os.fsync(handle.fileno())
    os.replace(temp, target)
finally:
    if temp is not None:
        temp.unlink(missing_ok=True)
print("Settings installed. Start the daemon and verify with transmission-remote -si.")
PY
