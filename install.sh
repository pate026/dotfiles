#!/usr/bin/env bash
# Symlink the dotfiles in this repo into $HOME.
# Idempotent: correct links are left alone, anything else is backed up first.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# repo path -> target path (relative to $HOME)
LINKS=(
    "bashrc:.bashrc"
    "tmux.conf:.tmux.conf"
    "vimrc:.vimrc"
    "starship.toml:.config/starship.toml"
    "bat/config:.config/bat/config"
)

backup() {
    local target="$1" bak="$1.bak"
    # Never clobber an earlier backup.
    if [ -e "$bak" ] || [ -L "$bak" ]; then
        bak="$target.bak.$(date +%Y%m%d%H%M%S)"
    fi
    mv "$target" "$bak"
    echo "  backed up $target -> $bak"
}

echo "Installing dotfiles from $DOTFILES_DIR"

for entry in "${LINKS[@]}"; do
    src="$DOTFILES_DIR/${entry%%:*}"
    target="$HOME/${entry#*:}"

    if [ ! -e "$src" ]; then
        echo "skip  $target (missing $src)"
        continue
    fi

    if [ -L "$target" ] && [ "$(readlink "$target")" = "$src" ]; then
        echo "ok    $target"
        continue
    fi

    mkdir -p "$(dirname "$target")"
    if [ -e "$target" ] || [ -L "$target" ]; then
        backup "$target"
    fi
    ln -s "$src" "$target"
    echo "link  $target -> $src"
done

echo "Done. Open a new shell (or 'exec \$SHELL') to apply."
