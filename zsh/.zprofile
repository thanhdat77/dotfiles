
# Omarchy environment (OMARCHY_PATH + mise shims + ~/.local/bin)
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

export LANG="${LANG:-en_US.UTF-8}"
# Add local ~/custom_scripts and ~/.cargo/bin to PATH
export PATH="$HOME/custom_scripts:$PATH"
[ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH"
# Tmux (only override when dotfiles .tmux.conf is stowed)
if [ -f "$HOME/.tmux.conf" ]; then
  export TMUX_CONF="$HOME/.tmux.conf"
fi
# zsh thing
export ZSH="$HOME/.oh-my-zsh"
# starship (only override when dotfiles starship.toml is stowed)
[ -f "$HOME/.config/starship/starship.toml" ] && export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

# ------------FZF--------------
# Set up fzf key bindings and fuzzy completion
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git "
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

export FZF_DEFAULT_OPTS="--height 50% --layout=default --border --color=hl:#2dd4bf"

# Setup fzf previews
export FZF_CTRL_T_OPTS="--preview 'bat --color=always -n --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --icons=always --tree --color=always {} | head -200'"

# fzf preview for tmux
export FZF_TMUX_OPTS=" -p90%,70% "  
# -----------------------------
