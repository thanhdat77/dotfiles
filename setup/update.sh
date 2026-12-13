#!/usr/bin/env bash
# update.sh — Check all tools, reinstall any that are missing or broken

set -euo pipefail

VERBOSE="${VERBOSE:-0}"
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

say()    { printf '\n\033[1;32m==\033[0m %s\n' "$*"; }
ok()     { printf '   \033[1;32m✓\033[0m %s\n' "$*"; }
missing(){ printf '   \033[1;31m✗\033[0m %s — reinstalling...\n' "$*"; }
have()   { command -v "$1" >/dev/null 2>&1; }

[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

IS_ARCH=0
if have pacman; then
  IS_ARCH=1
else
  UBUNTU_VER=$(lsb_release -rs 2>/dev/null | cut -d. -f1)
  UBUNTU_VER=${UBUNTU_VER:-0}
fi

LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"

say "checking linux tools"

# starship
if have starship; then ok "starship"; else
  missing "starship"
  if [ "$IS_ARCH" = "1" ]; then
    sudo pacman -S --needed --noconfirm starship || true
  else
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y
  fi
fi

# fzf
if have fzf; then ok "fzf"; else
  missing "fzf"
  if [ "$IS_ARCH" = "1" ]; then
    sudo pacman -S --needed --noconfirm fzf || true
  else
    [ "${UBUNTU_VER:-0}" -ge 20 ] && sudo apt install -y fzf || true
    if ! have fzf; then
      [ ! -d "$HOME/.fzf" ] && git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
      "$HOME/.fzf/install" --all --no-update-rc || true
    fi
  fi
fi

# zoxide
if have zoxide; then ok "zoxide"; else
  missing "zoxide"
  if [ "$IS_ARCH" = "1" ]; then
    sudo pacman -S --needed --noconfirm zoxide || true
  else
    [ "${UBUNTU_VER:-0}" -ge 22 ] && sudo apt install -y zoxide || true
    have zoxide || curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash || true
  fi
fi

# neovim
if have nvim; then ok "nvim"; else
  missing "nvim"
  if [ "$IS_ARCH" = "1" ]; then
    sudo pacman -S --needed --noconfirm neovim || true
  else
    curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz" -o /tmp/nvim.tar.gz
    sudo tar -C /opt -xzf /tmp/nvim.tar.gz && rm /tmp/nvim.tar.gz
  fi
fi

# sesh
if have sesh; then ok "sesh"; else
  missing "sesh"
  curl -fsSL "https://github.com/joshmedeski/sesh/releases/latest/download/sesh_Linux_x86_64.tar.gz" -o /tmp/sesh.tar.gz
  tar -C "$LOCAL_BIN" -xzf /tmp/sesh.tar.gz sesh && rm /tmp/sesh.tar.gz
fi

# tv (television)
if have tv; then ok "tv"; else
  missing "tv"
  if [ "$IS_ARCH" = "1" ]; then
    sudo pacman -S --needed --noconfirm television || true
  else
    curl -fsSL https://alexpasmantier.github.io/television/install.sh | bash || true
  fi
fi

say "checking CLI tools"

missing_cargo=()
for pkg in ripgrep fd-find bat eza broot atuin tealdeer yazi-fm yazi-cli; do
  case "$pkg" in
    ripgrep)  bin="rg";   arch_pkg="ripgrep"  ;;
    fd-find)  bin="fd";   arch_pkg="fd"       ;;
    tealdeer) bin="tldr"; arch_pkg="tealdeer" ;;
    yazi-fm)  bin="yazi"; arch_pkg="yazi"     ;;
    yazi-cli) bin="ya";   arch_pkg="yazi"     ;;
    *)        bin="$pkg"; arch_pkg="$pkg"     ;;
  esac

  if have "$bin"; then
    ok "$pkg ($bin)"
  elif [ "$IS_ARCH" = "1" ]; then
    missing "$pkg ($arch_pkg)"
    sudo pacman -S --needed --noconfirm "$arch_pkg" || true
  else
    missing "$pkg"
    missing_cargo+=("$pkg")
  fi
done

if [ "${#missing_cargo[@]}" -gt 0 ]; then
  if ! have cargo; then
    missing "cargo/rustup"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
  fi
  for pkg in "${missing_cargo[@]}"; do
    cargo install "$pkg" || true
  done
fi

say "all checks done"
