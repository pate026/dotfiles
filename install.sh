#!/usr/bin/env bash
set -e

DOTFILES_DIR="$HOME/dotfiles"
FILES=("bashrc" "tmux.conf" "vimrc")

echo "Asennetaan dotfiles-asetukset kansiosta $DOTFILES_DIR..."

for file in "${FILES[@]}"; do
    target="$HOME/.$file"
    source_file="$DOTFILES_DIR/$file"

    # Varmuuskopioi alkuperäinen tiedosto, jos se on olemassa eikä ole jo linkki
    if [ -f "$target" ] && [ ! -L "$target" ]; then
        echo "Varmuuskopioidaan vanha $target -> ${target}.bak"
        mv "$target" "${target}.bak"
    fi

    # Luo symbolinen linkki
    ln -sf "$source_file" "$target"
    echo "Linkitetty: $target -> $source_file"
done

echo "Valmis! Aja 'source ~/.bashrc' ottaaksesi muutokset heti käyttöön."
