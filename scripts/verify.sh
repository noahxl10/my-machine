#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

bash -n "${repo_root}/scripts/bootstrap-macos.sh"
bash -n "${repo_root}/scripts/install-sho.sh"
python3 -m py_compile "${repo_root}/bin/sho"

fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
mkdir -p "${fixture}/project/src" "${fixture}/project/node_modules/ignored" "${fixture}/project/.git"
printf 'ok\n' > "${fixture}/project/src/main.txt"
printf 'ignored\n' > "${fixture}/project/node_modules/ignored/file.txt"

output="$(python3 "${repo_root}/bin/sho" -d 2 "${fixture}/project")"
expected="project/
└── src/
    └── main.txt"

if [[ "$output" != "$expected" ]]; then
  printf 'Unexpected sho output.\nExpected:\n%s\nActual:\n%s\n' "$expected" "$output" >&2
  exit 1
fi

printf 'Verification passed.\n'
