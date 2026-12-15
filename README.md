# dotfiles

Shared shell, prompt and editor config for my machines (Linux Mint, Termux, Alpine VM, proot Ubuntu).

| File | Linked to |
|------|-----------|
| `bashrc` | `~/.bashrc` |
| `tmux.conf` | `~/.tmux.conf` |
| `vimrc` | `~/.vimrc` |
| `starship.toml` | `~/.config/starship.toml` |
| `bat/config` | `~/.config/bat/config` |

## Install

```sh
git clone https://github.com/pate026/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` is safe to re-run: links that are already correct are left alone,
and any existing file is moved to `<name>.bak` (or a timestamped `.bak`) before linking.

## Prompt

Starship's `os` module shows a per-OS symbol: Mint 🌿 (starship default),
Ubuntu ⚡, Android/Termux 🤖 (default), Alpine 🏔.
