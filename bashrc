# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi
# Lisää hakemisto PATHin alkuun vain, jos se on olemassa eikä ole jo mukana
# (estää duplikaatit, kun bashrc ladataan uudelleen tmuxissa ja alikuorissa)
path_prepend() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1:$PATH" ;;
    esac
}

# Polut ja työkalut
path_prepend "$HOME/.foundry/bin"
path_prepend "$HOME/.local/bin"
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash
[ -f /usr/share/doc/fzf/examples/completion.bash ] && source /usr/share/doc/fzf/examples/completion.bash
eval "$(zoxide init bash)"

# Järjestelmä ja navigointi
alias update='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y'
alias ..='cd ..'
alias ...='cd ../..'
alias ll='ls -alF --color=auto'
alias la='ls -A --color=auto'
alias c='clear'

# Git-aliasit
alias gs='git status -s'
alias ga='git add'
alias gc='git commit -m'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -n 15'
alias gp='git push'
alias gpl='git pull'
shopt -s autocd

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

alias ta="tmux new-session -A -s work"
PS1="\$ "
PS1="\w\$ "
PS1="\[\033[01;34m\]\w\[\033[00m\] \$ "

# eza-aliakset
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --git --group-directories-first'
alias lt='eza --tree --level=2 --icons'

# fd-alias sekä zoxide ja fzf aktivointi
alias fd='fdfind'
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash


# näyttää kaikki bash-aliakset siistissä taulukossa
wtf() {
    echo -e "\033[1;35m=== BASH-ALIAKSET ===\033[0m"
    alias | sed -E "s/^alias ([^=]+)='(.*)'$/\1\t\2/" | sort | awk -F'\t' '{printf "\033[1;32m%-10s\033[0m -> %s\n", $1, $2}'
}
eval "$(starship init bash)"
alias control-phone='ssh phone'
alias phone-update='ssh phone "pkg upgrade -y"'
alias phone-battery='ssh phone termux-battery-status'
to-phone() { scp "$@" phone:~/; }
# Vim-lunttilappu: "vimhelp" näyttää, "vimhelp edit" avaa muokattavaksi
vimhelp() { if [ "$1" = edit ]; then vim ~/.vimhelp.txt; else cat ~/.vimhelp.txt; fi; }
alias ls="eza -lah"
eval "$(zoxide init bash)"

# Git-aliakset
alias gs='git status -sb'
alias ga='git add'
alias gd='git diff'
alias gp='git push'
alias gpl='git pull'

# Termux: Ubuntu proot-distro -pikakomento
if command -v proot-distro &> /dev/null; then
    alias ubuntu='proot-distro login ubuntu'
fi

# Paikallinen AI-apuri (OnePlus 15 Ollama / Tailscale)
ai() {
    local model="qwen2.5-coder:7b"
    local host="http://100.83.23.67:11434"
    local prompt="$*"

    # Lue myös mahdollinen putkitettu syöte (stdin)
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

    # Puhelimessa käytetään paikallista ollama-komentoa, läppärillä Tailscale-rajapintaa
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
# Käynnistä tai liity 4 ikkunan dev-istuntoon (vain Linux Mint)
if ! command -v proot-distro &> /dev/null && [ ! -d "/data/data/com.termux" ]; then
    dev() {
        # Jos dev-istunto on jo olemassa, liity siihen suoraan
        if tmux has-session -t dev 2>/dev/null; then
            if [ -n "$TMUX" ]; then
                tmux switch-client -t dev
            else
                tmux attach -t dev
            fi
            return
        fi

        # Luo puhdas 3 ikkunan istunto taustalle
        tmux new-session -d -s dev -n "bash"
        tmux new-window -t dev -n "termux" "ssh -p 8022 u0_a607@100.83.23.67"
        tmux new-window -t dev -n "ubuntu" "ssh -p 8022 -t u0_a607@100.83.23.67 'proot-distro login ubuntu'"

        # Valitse 1:bash ja avaa istunto
        tmux select-window -t dev:1
        if [ -n "$TMUX" ]; then
            tmux switch-client -t dev
        else
            tmux attach -t dev
        fi
    }
fi


# OpenCode- ja Claude Code -ohjaus Ubuntun proot-distroon vain natiivissa Termuxissa
if [ -d "/data/data/com.termux" ] && [ "$(whoami)" != "root" ]; then
    # Aja komento Ubuntussa nykyisessä hakemistossa; %q säilyttää välilyönnit ja lainausmerkit
    _ubuntu_run() {
        local cmd dir
        printf -v cmd '%q ' "$@"
        printf -v dir '%q' "$PWD"
        proot-distro login ubuntu --shared-tmp -- bash -lc "export PATH=\"\$HOME/.local/bin:\$HOME/.opencode/bin:\$PATH\"; cd $dir 2>/dev/null || cd; $cmd"
    }
    opencode() { _ubuntu_run opencode "$@"; }
    claude() { _ubuntu_run claude "$@"; }
fi

# OpenCode PATH (Linux Mint / Ubuntu)
path_prepend "$HOME/.opencode/bin"

# --- Aliakset ---
alias c='clear'
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --git --group-directories-first'
alias la='eza -A --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -n 15'
alias update='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y'
