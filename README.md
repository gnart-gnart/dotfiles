# dotfiles

Everforest Dark setup for Ghostty, Neovim, zsh and Starship. Works on macOS and Linux.

| Path | Purpose |
|------|---------|
| `ghostty/config` | Everforest Dark, transparent blurred background (all platforms) |
| `ghostty/config.linux` | Bluefin GNOME window settings, loaded by `config` on Linux only |
| `nvim/init.lua` | Everforest Dark, transparent background (built-in `vim.pack`) |
| `zsh/.zshrc` | zsh config that loads Starship |
| `starship/starship.toml` | Nerd Font symbols preset, full path, Everforest colors |
| `install.sh` | Symlinks everything into place |

## Prerequisites

Install [Homebrew](https://brew.sh) (macOS and Linux). `install.sh` then uses it to install
`git zsh neovim starship`, plus Ghostty and Maple Mono NF on macOS.

On Linux the script downloads Maple Mono NF into `~/.local/share/fonts`. Ghostty is not installed by
the script: Bluefin ships it, and other distros should follow https://ghostty.org/docs/install.

Neovim 0.12+ is required because the config uses the built-in `vim.pack` plugin manager.

## Install from GitHub

1. Push this folder to a GitHub repo (e.g. `youruser/dotfiles`).
2. On the target machine:
```sh
git clone https://github.com/youruser/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```
3. On Linux the script adds a snippet to `~/.bashrc` that starts zsh, because Homebrew's zsh is not in `/etc/shells` and `chsh` rejects it. On macOS, optionally run `chsh -s "$(command -v zsh)"`.
4. Restart the terminal. Neovim installs the theme plugin on first launch.

## Install from the zip

```sh
unzip dotfiles.zip -d ~/dotfiles
cd ~/dotfiles
./install.sh
```

The script installs the tools with Homebrew, then symlinks into `~/.zshrc` and `~/.config/{starship.toml,nvim,ghostty}`. On Linux the Ghostty config is linked as `config.ghostty`.
Existing files are moved to `~/.dotfiles-backup/<timestamp>/`. Re-running is safe.
Because these are symlinks, keep the repo folder where it is.

## Notes

- Ghostty blur: `background-blur = 30` is set everywhere. On Linux the intensity is ignored and blur only shows if the compositor supports it (Wayland `ext-background-effect-v1`, or KWin on X11).
- Starship icons render because the Maple Mono NF font includes Nerd Font symbols.
