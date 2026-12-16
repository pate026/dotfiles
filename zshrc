# ~/.zshrc — pate026 dotfiles (Linux Mint)
# Symlinkattu reposta: github.com/pate026/dotfiles
# Muokkaa tätä tiedostoa repossa, älä ~/.zshrc:ssä.
# Pohjana bashrc: samat aliakset ja funktiot zsh-muodossa.

# --- Historia ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=1000
SAVEHIST=2000
setopt APPEND_HISTORY        # lisää historiaan, älä korvaa (vrt. histappend)
setopt INC_APPEND_HISTORY    # tallenna komento heti, ei vasta kuoren sulkeutuessa
setopt HIST_IGNORE_DUPS      # ei peräkkäisiä tuplia (vrt. ignoredups)
setopt HIST_IGNORE_SPACE     # välilyönnillä alkava komento ei jää historiaan (vrt. ignorespace)
setopt AUTO_CD               # hakemiston nimi pelkkänä vaihtaa hakemistoon (vrt. autocd)
setopt INTERACTIVE_COMMENTS  # salli #-kommentit myös komentorivillä

# lesspipe
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# --- Näppäimet ---
bindkey -e                          # Emacs-tyyli kuten bashissa
bindkey '^[[H'    beginning-of-line # Home
bindkey '^[[F'    end-of-line       # End
bindkey '^[[3~'   delete-char       # Delete
bindkey '^[[1;5C' forward-word      # Ctrl+oikea
bindkey '^[[1;5D' backward-word     # Ctrl+vasen

# --- Täydennys ---
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select                         # valitse nuolinäppäimillä
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'     # kirjainkoko ei haittaa

# --- PATH ---
# typeset -U poistaa tuplat automaattisesti
typeset -U path
# Lisää hakemisto PATHin alkuun vain jos se on olemassa
path_prepend() {
    [ -d "$1" ] && path=("$1" $path)
    return 0
}

path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.foundry/bin"
path_prepend "$HOME/.opencode/bin"

# --- fzf ---
[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[ -f /usr/share/doc/fzf/examples/completion.zsh ] && source /usr/share/doc/fzf/examples/completion.zsh

# --- zoxide ---
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# --- nvm ---
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"

# --- Starship prompt ---
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# ============================================================
#  ALIAKSET — samat kuin bashrc:ssä
# ============================================================

# Navigointi ja tiedostot
alias c='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --git --group-directories-first'
alias la='eza -A --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias fd='fdfind'

# Git
alias gs='git status -sb'
alias ga='git add'
alias gc='git commit -m'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -n 15'
alias gp='git push'
alias gpl='git pull'

# Järjestelmä
alias update='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y'

# tmux
alias ta='tmux new-session -A -s work'

# Puhelin (SSH)
alias control-phone='ssh phone'
alias phone-update='ssh phone "pkg upgrade -y"'
alias phone-battery='ssh phone termux-battery-status'
to-phone() { scp "$@" phone:~/; }

# Vim-lunttilappu
vimhelp() { if [ "$1" = edit ]; then vim ~/.vimhelp.txt; else cat ~/.vimhelp.txt; fi; }

# Näytä kaikki aliakset siistissä taulukossa (zsh:n aliases-taulusta)
wtf() {
    printf '\033[1;35m=== ZSH-ALIAKSET ===\033[0m\n'
    local name
    for name in ${(ok)aliases}; do
        printf '\033[1;32m%-14s\033[0m -> %s\n' "$name" "${aliases[$name]}"
    done
}

# ============================================================
#  Paikallinen AI-apuri (Ollama / Tailscale)
# ============================================================
ai() {
    local model="qwen2.5-coder:7b"
    local host="http://100.83.23.67:11434"
    local prompt="$*"

    # Lue myös putkitettu syöte (stdin)
    if [ ! -t 0 ]; then
        local piped
        piped=$(cat)
        if [ -n "$prompt" ]; then
            prompt="$prompt"$'\n\n'"$piped"
        else
            prompt="$piped"
        fi
    fi

    if [ -z "$prompt" ]; then
        echo "Käyttö: ai <kysymys>  tai  cat tiedosto | ai <ohje>"
        return 1
    fi

    # Jos ollama on asennettu paikallisesti, käytä sitä; muuten Tailscale-rajapinta
    if command -v ollama &> /dev/null; then
        ollama run "$model" "$prompt"
    else
        python3 -c '
import json, sys, urllib.request

url = sys.argv[1] + "/api/generate"
payload = json.dumps({
    "model": sys.argv[2],
    "prompt": sys.argv[3],
    "stream": True
}).encode("utf-8")

req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
try:
    with urllib.request.urlopen(req, timeout=120) as resp:
        for line in resp:
            chunk = json.loads(line.decode("utf-8"))
            sys.stdout.write(chunk.get("response", ""))
            sys.stdout.flush()
        print()
except Exception as e:
    print(f"Virhe yhteydessä puhelimen Ollama-palvelimeen ({sys.argv[1]}): {e}", file=sys.stderr)
' "$host" "$model" "$prompt"
    fi
}

# ============================================================
#  dev-istunto (3 tmux-ikkunaa)
# ============================================================
dev() {
    if tmux has-session -t dev 2>/dev/null; then
        if [ -n "$TMUX" ]; then
            tmux switch-client -t dev
        else
            tmux attach -t dev
        fi
        return
    fi

    tmux new-session -d -s dev -n "zsh"
    tmux new-window -t dev -n "termux" "ssh -p 8022 u0_a607@100.83.23.67"
    tmux new-window -t dev -n "ubuntu" "ssh -p 8022 -t u0_a607@100.83.23.67 'proot-distro login ubuntu'"

    tmux select-window -t dev:1
    if [ -n "$TMUX" ]; then
        tmux switch-client -t dev
    else
        tmux attach -t dev
    fi
}

# ============================================================
#  Lisäosat (asennus: sudo apt install zsh-autosuggestions zsh-syntax-highlighting)
# ============================================================
# Automaattiset ehdotukset historiasta; hyväksy oikealla nuolella tai End-näppäimellä
[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Syntaksikorostus — ladattava aina viimeisenä
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
    source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
