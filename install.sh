#!/usr/bin/env bash
# Installer for Starship + Catppuccin Mocha configuration.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/osiic/starship/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/osiic/starship/main/install.sh | bash -s -- --config-only

set -euo pipefail

RAW_CONFIG_URL="${STARSHIP_RAW_URL:-https://raw.githubusercontent.com/osiic/starship/main/starship.toml}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET_CONFIG="$CONFIG_DIR/starship.toml"
CONFIG_ONLY=false

for arg in "$@"; do
  case "$arg" in
    --config-only) CONFIG_ONLY=true ;;
    -h|--help)
      cat <<'EOF'
Usage: install.sh [OPTIONS]

Options:
  --config-only   Only deploy starship.toml and shell init (skip installing starship binary)
  -h, --help      Show this help message
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

run_priv() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  elif command -v doas >/dev/null 2>&1; then
    doas "$@"
  else
    err "Root privileges required for: $*"
    return 1
  fi
}

install_starship() {
  if command -v starship >/dev/null 2>&1; then
    ok "Starship already installed: $(starship --version | head -n 1)"
    return
  fi

  log "Installing Starship..."
  if command -v pacman >/dev/null 2>&1; then
    run_priv pacman -S --needed --noconfirm starship
  elif [ "$(uname -s)" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    brew install starship
  elif command -v curl >/dev/null 2>&1; then
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y
  else
    err "Could not install starship automatically (pacman/brew/curl unavailable)."
    return 1
  fi
}

deploy_config() {
  mkdir -p "$CONFIG_DIR"

  local local_source=""
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [ -f "$script_dir/starship.toml" ]; then
      local_source="$script_dir/starship.toml"
    fi
  fi

  if [ -L "$TARGET_CONFIG" ]; then
    ok "$TARGET_CONFIG is already a symlink; leaving symlink intact."
    return
  fi

  if [ -f "$TARGET_CONFIG" ]; then
    local backup="${TARGET_CONFIG}.backup.$(date +%Y%m%d-%H%M%S)"
    warn "Backing up existing config to $backup"
    cp "$TARGET_CONFIG" "$backup"
  fi

  if [ -n "$local_source" ]; then
    log "Copying local starship.toml to $TARGET_CONFIG..."
    cp "$local_source" "$TARGET_CONFIG"
  else
    log "Downloading starship.toml to $TARGET_CONFIG..."
    curl -fsSL "$RAW_CONFIG_URL" -o "$TARGET_CONFIG"
  fi

  ok "Deployed config to $TARGET_CONFIG"
}

append_init_if_missing() {
  local rc_file="$1"
  local init_line="$2"

  if [ -f "$rc_file" ] && ! grep -q 'starship init' "$rc_file"; then
    printf '\n# Starship prompt\n%s\n' "$init_line" >> "$rc_file"
    ok "Added starship init to $rc_file"
  fi
}

setup_shell_init() {
  log "Checking shell startup files..."
  append_init_if_missing "$HOME/.bashrc" 'eval "$(starship init bash)"'
  append_init_if_missing "$HOME/.zshrc" 'eval "$(starship init zsh)"'
}

main() {
  if [ "$CONFIG_ONLY" = false ]; then
    install_starship
  fi

  deploy_config
  setup_shell_init
  ok "Done! Restart your terminal or run: source ~/.bashrc"
}

main "$@"
