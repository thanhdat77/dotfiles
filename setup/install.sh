#!/usr/bin/env bash
# install.sh — Fresh machine setup: runs installs, stows dotfiles, syncs nvim
# Usage:
#   bash setup/install.sh                  # full setup
#   bash setup/install.sh --minimal        # minimal: zsh, nvim, atuin
#   bash setup/install.sh zsh nvim atuin   # selected stow packages

set -euo pipefail

VERBOSE="${VERBOSE:-0}"
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

say() { printf '\n\033[1;32m==\033[0m %s\n' "$*"; }
info() { printf '   %s\n' "$*"; }
log() { [ "$VERBOSE" = "1" ] && printf '   %s\n' "$*" || true; }
have() { command -v "$1" >/dev/null 2>&1; }

MINIMAL=0
SELECTED_PKGS=()
if [ "${1:-}" = "--minimal" ]; then
  MINIMAL=1
  SELECTED_PKGS=(zsh nvim atuin herdr fcitx5 ghostty)
elif [ "$#" -gt 0 ]; then
  SELECTED_PKGS=("$@")
else
  SELECTED_PKGS=(zsh tmux starship yazi scripts atuin nvim sesh television lazygit herdr fcitx5 ghostty)
fi

if [ "$MINIMAL" = "1" ]; then
  bash "$DOTFILES_DIR/setup/linux_install.sh" --minimal
else
  bash "$DOTFILES_DIR/setup/linux_install.sh"
  bash "$DOTFILES_DIR/setup/cargo_install.sh"
  bash "$DOTFILES_DIR/setup/update.sh"
fi

# stow dotfiles
say "stow dotfiles (${SELECTED_PKGS[*]})"
cd "$DOTFILES_DIR"

STOW_LINKS=()
for pkg in "${SELECTED_PKGS[@]}"; do
  case "$pkg" in
    zsh)        STOW_LINKS+=("$HOME/.zshrc" "$HOME/.zprofile") ;;
    tmux)       STOW_LINKS+=("$HOME/.tmux.conf" "$HOME/.tmux.resurrect.conf" "$HOME/.tmux.theme.conf") ;;
    starship)   STOW_LINKS+=("$HOME/.config/starship") ;;
    yazi)       STOW_LINKS+=("$HOME/.config/yazi") ;;
    sesh)       STOW_LINKS+=("$HOME/.config/sesh") ;;
    television) STOW_LINKS+=("$HOME/.config/television") ;;
    atuin)      STOW_LINKS+=("$HOME/.config/atuin") ;;
    nvim)       STOW_LINKS+=("$HOME/.config/nvim") ;;
    lazygit)    STOW_LINKS+=("$HOME/.config/lazygit/config.yml") ;;
    herdr)
      mkdir -p "$HOME/.config/herdr/plugins"
      STOW_LINKS+=("$HOME/.config/herdr/config.toml" "$HOME/.config/herdr/plugins/config")
      ;;
    fcitx5)
      mkdir -p "$HOME/.config/fcitx5/conf" "$HOME/.config/fcitx5/unikey"
      STOW_LINKS+=(
        "$HOME/.config/fcitx5/profile"
        "$HOME/.config/fcitx5/conf/unikey.conf"
        "$HOME/.config/fcitx5/unikey/keymap.txt"
      )
      ;;
    ghostty)
      mkdir -p "$HOME/.config/ghostty"
      STOW_LINKS+=("$HOME/.config/ghostty/config")
      ;;
    scripts)    STOW_LINKS+=("$HOME/custom_scripts") ;;
  esac
done

bash "$DOTFILES_DIR/setup/backup_existing.sh" "${STOW_LINKS[@]}"

for link in "${STOW_LINKS[@]}"; do
  if [ -L "$link" ]; then
    rm "$link"
    log "Removed old symlink: $link"
  elif [ -f "$link" ]; then
    rm "$link"
    log "Removed old file: $link"
  elif [ -d "$link" ]; then
    rm -rf "$link"
    log "Removed backed-up directory: $link"
  fi
done

for pkg in "${SELECTED_PKGS[@]}"; do
  if stow -t "$HOME" "$pkg" 2>/dev/null; then
    info "stow $pkg — ok"
  else
    info "stow $pkg — FAILED (skipped)"
  fi
done

# nvim plugin sync
if printf '%s\n' "${SELECTED_PKGS[@]}" | grep -qx nvim && have nvim; then
  say "nvim plugin sync"
  info "Syncing lazy.nvim plugins..."
  nvim --headless "+Lazy! sync" +qa 2>&1 || true
fi

say "All done! Restart your shell: exec zsh"
