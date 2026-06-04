#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dev_root="${DEV_ROOT:-/develop}"
omp_install_mode="${OMP_INSTALL_MODE:-}"
omp_ref="${OMP_REF:-}"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This bootstrap is for macOS only." >&2
  exit 1
fi

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi

  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

load_homebrew_env() {
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

ensure_develop_root() {
  if [[ -d "$dev_root" ]]; then
    return
  fi

  if [[ "$dev_root" == "$HOME"/* ]]; then
    mkdir -p "$dev_root"
    return
  fi

  sudo mkdir -p "$dev_root"
  sudo chown "$(id -un):$(id -gn)" "$dev_root"
}

ensure_bun() {
  if command -v bun >/dev/null 2>&1; then
    return
  fi

  echo "Installing Bun..."
  curl -fsSL https://bun.sh/install | bash
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
}

install_oh_my_pi() {
  local args=()
  if [[ -n "$omp_install_mode" ]]; then
    case "$omp_install_mode" in
      source|binary) args+=("--${omp_install_mode}") ;;
      *) echo "OMP_INSTALL_MODE must be empty, source, or binary." >&2; exit 1 ;;
    esac
  fi
  if [[ -n "$omp_ref" ]]; then
    args+=("--ref" "$omp_ref")
  fi

  if command -v omp >/dev/null 2>&1 && [[ ${#args[@]} -eq 0 ]]; then
    return
  fi

  echo "Installing Oh My Pi..."
  local installer
  installer="$(mktemp)"
  curl -fsSL https://raw.githubusercontent.com/can1357/oh-my-pi/main/scripts/install.sh -o "$installer"
  sh "$installer" "${args[@]}"
  rm -f "$installer"
}

ensure_homebrew
load_homebrew_env
brew bundle --file "${repo_root}/Brewfile"
ensure_develop_root
ensure_bun
"${repo_root}/scripts/install-sho.sh"
install_oh_my_pi

cat <<EOF

Dev environment bootstrap complete.
Workspace: ${dev_root}
Neovim: $(command -v nvim || printf 'not found')
Oh My Pi: $(command -v omp || printf 'not found until shell restart')
sho: $(command -v sho || printf '%s/.local/bin/sho' "$HOME")
EOF
