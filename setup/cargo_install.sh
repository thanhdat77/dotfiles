#!/usr/bin/env bash
# cargo_install.sh — Install Rust toolchain + missing cargo packages (skipped when already installed via pacman)

set -euo pipefail

VERBOSE="${VERBOSE:-0}"

say()  { printf '\n\033[1;32m==\033[0m %s\n' "$*"; }
info() { printf '   %s\n' "$*"; }
log()  { [ "$VERBOSE" = "1" ] && printf '   %s\n' "$*" || true; }
have() { command -v "$1" >/dev/null 2>&1; }

[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

# Determine which CLI tools are still missing before bootstrapping rustup
missing_crates=()
for spec in "ripgrep:rg" "fd-find:fd" "bat:bat" "eza:eza" "broot:broot" "atuin:atuin" "tealdeer:tldr"; do
  crate="${spec%%:*}"
  bin="${spec##*:}"
  if ! have "$bin"; then
    missing_crates+=("$crate")
  fi
done

if [ "${#missing_crates[@]}" -eq 0 ]; then
  say "cargo packages"
  info "All Rust CLI tools are already installed (skipping rustup/cargo)."
  exit 0
fi

# rustup
say "rustup"
if ! have rustup; then
  info "Installing rustup..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi

[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

if ! have cargo; then
  say "ERROR: cargo not found. Run: source ~/.cargo/env then re-run."
  exit 1
fi

rustup toolchain install stable >/dev/null 2>&1 || true
rustup default stable             >/dev/null 2>&1 || true

# cargo packages
say "cargo packages"
for crate in "${missing_crates[@]}"; do
  log "cargo install $crate"
  cargo install "$crate" || true
done

say "cargo done"
