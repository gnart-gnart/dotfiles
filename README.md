# dotfiles

Everforest Dark setup for Ghostty, Neovim, zsh and Starship. Works on macOS, Linux and Windows (Windows Terminal + WSL).

| Path | Purpose |
|------|---------|
| `ghostty/config` | Everforest Dark, transparent blurred background (all platforms) |
| `ghostty/config.linux` | Bluefin GNOME window settings, loaded by `config` on Linux only |
| `nvim/init.lua` | Everforest Dark, transparent background, render-markdown (built-in `vim.pack`) |
| `zsh/.zshrc` | zsh config that loads Starship; aliases `kiro`, `unlock` |
| `starship/starship.toml` | Nerd Font symbols preset, full path, Everforest colors |
| `windows/install.ps1` | Windows Terminal + WSL (Ubuntu) setup that mirrors Ghostty |
| `install.sh` | Symlinks everything into place (also runs inside WSL) |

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

## Windows Terminal + WSL (Ubuntu)

Gives Windows Terminal the same look as Ghostty: Everforest Dark Hard, Maple Mono NF 14, 85% opacity with an acrylic background, and the same zsh, Starship and Neovim config inside Ubuntu.
No clone is needed. Open PowerShell (not as admin) and run:

```powershell
irm https://raw.githubusercontent.com/gnart-gnart/dotfiles/main/windows/install.ps1 | iex
```

The script:
1. Installs Maple Mono NF for the current user.
2. Backs up Windows Terminal's `settings.json`, then adds the color scheme, font, acrylic and a default `Ubuntu (dotfiles)` profile.
3. Installs Ubuntu if missing (`wsl --install`; finish the first-run setup and re-run the command).
4. Runs `install.sh` inside Ubuntu, which installs apt prerequisites and Homebrew, then `git zsh neovim starship`. It downloads this repo to `~/dotfiles` and symlinks the configs.

Requirements: Windows Terminal (`winget install Microsoft.WindowsTerminal`) launched once, and WSL 2. Set `$env:DOTFILES_DISTRO` first to use a distro name other than `Ubuntu`.
Differences from Ghostty: acrylic blur strength is fixed by Windows (the `opacity` setting only controls transparency), and acrylic shows only while the window is focused. Windows Terminal has no titlebar blending like macOS Ghostty. Managed work PCs may block font installs or WSL; the font step then needs IT or a manual install.

## Notes

- Ghostty blur: `background-blur = 30` is set everywhere. On Linux the intensity is ignored and blur only shows if the compositor supports it (Wayland `ext-background-effect-v1`, or KWin on X11).
- Starship icons render because the Maple Mono NF font includes Nerd Font symbols.
