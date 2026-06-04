#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
install_dir="${HOME}/.local/bin"
sho_src="${repo_root}/bin/sho"
sho_dst="${install_dir}/sho"
managed_start="# >>> my-machine >>>"
managed_end="# <<< my-machine <<<"

mkdir -p "$install_dir"
install -m 0755 "$sho_src" "$sho_dst"

ensure_shell_block() {
  local rc_file="$1"
  mkdir -p "$(dirname "$rc_file")"
  touch "$rc_file"

  local tmp_file
  tmp_file="$(mktemp)"

  python3 - "$rc_file" "$tmp_file" "$managed_start" "$managed_end" <<'PY'
from pathlib import Path
import sys

rc_file = Path(sys.argv[1])
tmp_file = Path(sys.argv[2])
start = sys.argv[3]
end = sys.argv[4]
text = rc_file.read_text() if rc_file.exists() else ""
lines = text.splitlines()
out = []
skipping = False
for line in lines:
    if line == start:
        skipping = True
        continue
    if line == end:
        skipping = False
        continue
    if not skipping:
        out.append(line)

block = [
    start,
    'export PATH="$HOME/.local/bin:$PATH"',
    end,
]
while out and out[-1] == "":
    out.pop()
if out:
    out.append("")
out.extend(block)
tmp_file.write_text("\n".join(out) + "\n")
PY

  mv "$tmp_file" "$rc_file"
}

ensure_shell_block "${HOME}/.zshrc"
ensure_shell_block "${HOME}/.bashrc"

echo "Installed sho to ${sho_dst} and updated zsh/bash PATH hooks."
