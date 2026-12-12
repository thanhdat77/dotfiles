#!/usr/bin/env bash
# Set up the global Python formatter hook from this dotfiles checkout.
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

for command in git stow uv; do
    command -v "$command" >/dev/null || {
        echo "Missing required command: $command" >&2
        exit 1
    }
done

stow --restow --dir "$DOTFILES_DIR" --target "$HOME" formater
uv tool install --reinstall yapf==0.43.0
uv tool install --reinstall ruff
uv tool install --reinstall pre-commit
git config --global init.templateDir "$HOME/.git-template"

echo "Formatter hook installed. New repositories will receive it automatically."
