# ~/.bashrc — pate026 dotfiles
# Symlinkattu reposta: github.com/pate026/dotfiles
# Muokkaa tätä tiedostoa repossa, älä ~/.bashrc:ssä.

# Jos ei-interaktiivinen kuori, lopeta tähän
case $- in
    *i*) ;;
      *) return;;
esac

# --- Historia ---
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s checkwinsize
shopt -s autocd

# lesspipe
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# --- Bash-completion ---
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# --- PATH ---
# Lisää hakemisto PATHin alkuun vain jos se on olemassa eikä ole jo mukana
path_prepend() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1:$PATH" ;;
    esac
}

path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.foundry/bin"
path_prepend "$HOME/.opencode/bin"

# --- fzf ---
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash
[ -f /usr/share/doc/fzf/examples/completion.bash ] && source /usr/share/doc/fzf/examples/completion.bash

# --- zoxide ---
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"

# --- nvm ---
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# --- Starship prompt ---
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"

# ============================================================
#  ALIAKSET — jokainen määritellään täsmälleen kerran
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

# Näytä kaikki aliakset siistissä taulukossa
wtf() {
    echo -e "\033[1;35m=== BASH-ALIAKSET ===\033[0m"
    alias | sed -E "s/^alias ([^=]+)='(.*)'$/\1\t\2/" | sort | awk -F'\t' '{printf "\033[1;32m%-10s\033[0m -> %s\n", $1, $2}'
}

# ============================================================
#  TERMUX: Ubuntu proot-distro
# ============================================================
if command -v proot-distro &> /dev/null; then
    alias ubuntu='proot-distro login ubuntu'
fi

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

    # Puhelimessa paikallinen ollama, muualla Tailscale-rajapinta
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
#  Linux Mint: dev-istunto (4 tmux-ikkunaa)
# ============================================================
if ! command -v proot-distro &> /dev/null && [ ! -d "/data/data/com.termux" ]; then
    dev() {
        if tmux has-session -t dev 2>/dev/null; then
            if [ -n "$TMUX" ]; then
                tmux switch-client -t dev
            else
                tmux attach -t dev
            fi
            return
        fi

        tmux new-session -d -s dev -n "bash"
        tmux new-window -t dev -n "termux" "ssh -p 8022 u0_a607@100.83.23.67"
        tmux new-window -t dev -n "ubuntu" "ssh -p 8022 -t u0_a607@100.83.23.67 'proot-distro login ubuntu'"

        tmux select-window -t dev:1
        if [ -n "$TMUX" ]; then
            tmux switch-client -t dev
        else
            tmux attach -t dev
        fi
    }
fi

# ============================================================
#  Termux: aja opencode/claude Ubuntun prootissa
# ============================================================
if [ -d "/data/data/com.termux" ] && [ "$(whoami)" != "root" ]; then
    # Aja komento Ubuntussa nykyisessä hakemistossa; %q säilyttää välilyönnit
    _ubuntu_run() {
        local cmd dir
        printf -v cmd '%q ' "$@"
        printf -v dir '%q' "$PWD"
        proot-distro login ubuntu --shared-tmp -- bash -lc "export PATH=\"\$HOME/.local/bin:\$HOME/.opencode/bin:\$PATH\"; cd $dir 2>/dev/null || cd; $cmd"
    }
    opencode() { _ubuntu_run opencode "$@"; }
    claude() { _ubuntu_run claude "$@"; }
fi
