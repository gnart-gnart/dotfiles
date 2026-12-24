# dotfiles

Everforest Dark setup for Ghostty, Neovim, zsh and Starship. Works on macOS and Linux.

| Path | Purpose |
|------|---------|
| `ghostty/config` | Everforest Dark, transparent blurred background |
| `nvim/init.lua` | Everforest Dark, transparent background (built-in `vim.pack`) |
| `zsh/.zshrc` | zsh config that loads Starship |
| `starship/starship.toml` | Nerd Font symbols preset, full path, Everforest colors |
| `install.sh` | Symlinks everything into place |

## Prerequisites

Install [Homebrew](https://brew.sh) (macOS and Linux). `install.sh` then uses it to install
`git zsh neovim starship` (plus Ghostty and Maple Mono on macOS).

On Linux, Ghostty and Maple Mono are not in Homebrew: see https://ghostty.org/docs/install
and https://github.com/subframe7536/maple-font.

Neovim 0.12+ is required because the config uses the built-in `vim.pack` plugin manager.

## Install from GitHub

1. Push this folder to a GitHub repo (e.g. `youruser/dotfiles`).
2. On the target machine:
```sh
git clone https://github.com/youruser/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```
3. Optionally make zsh your default shell: `chsh -s "$(command -v zsh)"`.
4. Restart the terminal. Neovim installs the theme plugin on first launch.

## Install from the zip

```sh
unzip dotfiles.zip -d ~/dotfiles
cd ~/dotfiles
./install.sh
```

The script installs the tools with Homebrew, then symlinks into `~/.zshrc` and `~/.config/{starship.toml,nvim,ghostty/config}`.
Existing files are moved to `~/.dotfiles-backup/<timestamp>/`. Re-running is safe.
Because these are symlinks, keep the repo folder where it is.

## Notes

- Ghostty blur: `background-blur-radius` works on macOS and KDE Linux; elsewhere only transparency applies.
- Starship icons render because the Maple Mono NF font (installed by `install.sh`) includes Nerd Font symbols.
