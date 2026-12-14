#!/usr/bin/env bash
# linux_install.sh — Install system packages, shell, and binaries
# Supports Arch/Omarchy (pacman) and Ubuntu/Debian (apt)

set -euo pipefail

VERBOSE="${VERBOSE:-0}"
MINIMAL=0
[ "${1:-}" = "--minimal" ] && MINIMAL=1

say() { printf '\n\033[1;32m==\033[0m %s\n' "$*"; }
info() { printf '   %s\n' "$*"; }
log() { [ "$VERBOSE" = "1" ] && printf '   %s\n' "$*" || true; }
have() { command -v "$1" >/dev/null 2>&1; }

IS_ARCH=0
if have pacman; then
  IS_ARCH=1
fi

install_arch_pkgs() {
  local missing=()
  local pkg
  for pkg in "$@"; do
    pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done
  if [ "${#missing[@]}" -eq 0 ]; then
    info "All Arch packages already installed."
    return 0
  fi
  info "Installing Arch packages: ${missing[*]}"
  if have omarchy-pkg-add && [ -t 0 ]; then
    omarchy-pkg-add "${missing[@]}"
  elif [ -t 0 ]; then
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  elif have pkexec; then
    pkexec /usr/bin/pacman -S --needed --noconfirm "${missing[@]}"
  else
    sudo pacman -S --needed --noconfirm "${missing[@]}"
  fi
}

# base packages
say "STAGE 1: base packages"
if [ "$IS_ARCH" = "1" ]; then
  if [ "$MINIMAL" = "1" ]; then
    install_arch_pkgs \
      git curl unzip zsh stow atuin neovim fcitx5-unikey \
      fzf zoxide starship ripgrep fd bat eza wl-clipboard
  else
    install_arch_pkgs \
      git curl unzip wget zsh base-devel tmux stow fcitx5-unikey \
      fzf zoxide neovim starship ripgrep fd bat eza \
      broot atuin tealdeer yazi television tree wl-clipboard
  fi
else
  UBUNTU_VER=$(lsb_release -rs 2>/dev/null | cut -d. -f1)
  UBUNTU_VER=${UBUNTU_VER:-0}
  sudo apt update -qq || true
  if [ "$MINIMAL" = "1" ]; then
    sudo apt install -y git curl unzip zsh stow || true
  else
    sudo apt install -y git curl unzip wget zsh build-essential tmux stow || true
  fi
fi

# TPM (matches TMUX_PLUGIN_MANAGER_PATH in tmux/.tmux.conf)
if [ "$MINIMAL" = "0" ]; then
  TPM_DIR="$HOME/.config/tmux/.tmux/plugins/tpm"
  if [ ! -d "$TPM_DIR" ]; then
    mkdir -p "$(dirname "$TPM_DIR")"
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR" || true
  fi
fi

# oh-my-zsh + plugins
say "STAGE 2: shell"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || true
fi

ZSH_PLUGINS="$HOME/.oh-my-zsh/custom/plugins"
mkdir -p "$ZSH_PLUGINS"
[ -d "$ZSH_PLUGINS/zsh-vi-mode" ] || git clone https://github.com/jeffreytse/zsh-vi-mode "$ZSH_PLUGINS/zsh-vi-mode"
[ -d "$ZSH_PLUGINS/zsh-autosuggestions" ] || git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_PLUGINS/zsh-autosuggestions"
[ -d "$ZSH_PLUGINS/zsh-syntax-highlighting" ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_PLUGINS/zsh-syntax-highlighting"
[ -d "$ZSH_PLUGINS/fzf-tab" ] || git clone https://github.com/Aloxaf/fzf-tab "$ZSH_PLUGINS/fzf-tab"

# starship, fzf, zoxide
say "STAGE 3: prompt & shell tools"
if ! have starship; then
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y
fi

if ! have fzf; then
  [ "$IS_ARCH" = "0" ] && [ "${UBUNTU_VER:-0}" -ge 20 ] && sudo apt install -y fzf || true
  if ! have fzf; then
    [ ! -d "$HOME/.fzf" ] && git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
    "$HOME/.fzf/install" --all --no-update-rc || true
  fi
fi

if ! have zoxide; then
  [ "$IS_ARCH" = "0" ] && [ "${UBUNTU_VER:-0}" -ge 22 ] && sudo apt install -y zoxide || true
  if ! have zoxide; then
    curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash || true
  fi
fi

# neovim, sesh, yazi, tv
say "STAGE 4: binary installs"
LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"

if ! have nvim; then
  info "Installing neovim..."
  curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz" -o /tmp/nvim.tar.gz
  tar -C "$HOME/.local" -xzf /tmp/nvim.tar.gz
  ln -sf "$HOME/.local/nvim-linux-x86_64/bin/nvim" "$LOCAL_BIN/nvim"
  rm /tmp/nvim.tar.gz
fi

if [ "$MINIMAL" = "0" ] && ! have sesh; then
  info "Installing sesh..."
  curl -fsSL "https://github.com/joshmedeski/sesh/releases/latest/download/sesh_Linux_x86_64.tar.gz" -o /tmp/sesh.tar.gz
  tar -C "$LOCAL_BIN" -xzf /tmp/sesh.tar.gz sesh
  rm /tmp/sesh.tar.gz
fi

if [ "$MINIMAL" = "0" ] && ! have yazi; then
  info "Installing yazi..."
  curl -fsSL "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-gnu.zip" -o /tmp/yazi.zip
  unzip -q /tmp/yazi.zip -d /tmp/yazi-extracted
  mv /tmp/yazi-extracted/yazi-*/yazi "$LOCAL_BIN/"
  mv /tmp/yazi-extracted/yazi-*/ya "$LOCAL_BIN/"
  rm -rf /tmp/yazi.zip /tmp/yazi-extracted
fi

# win32yank — WSL2 clipboard bridge
if grep -qi microsoft /proc/version 2>/dev/null && ! have win32yank.exe; then
  info "Installing win32yank (WSL2 clipboard)..."
  curl -fsSL "https://github.com/equalsraf/win32yank/releases/latest/download/win32yank-x64.zip" -o /tmp/win32yank.zip
  unzip -q /tmp/win32yank.zip win32yank.exe -d "$LOCAL_BIN"
  chmod +x "$LOCAL_BIN/win32yank.exe"
  rm /tmp/win32yank.zip
fi

if [ "$MINIMAL" = "0" ] && ! have tv; then
  info "Installing tv"
  curl -fsSL https://alexpasmantier.github.io/television/install.sh | bash
fi

say "linux done"
