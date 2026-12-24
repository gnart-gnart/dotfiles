# dotfiles

The same terminal setup on Bluefin, Windows (WSL2) and macOS: WezTerm, Neovim, Zsh,
Starship, Leaf and the JetBrains Mono Nerd Font, themed with Bamboo Multiplex.

## Prerequisites

1. **Install WezTerm first.** No script installs or updates it.
   - Bluefin: `flatpak install flathub org.wezfurlong.wezterm`
   - Windows: `winget install -e --id wez.wezterm` (in Windows)
   - macOS: see <https://wezterm.org/install/macos.html>
2. Platform requirements:
   - Bluefin: Homebrew (ships with Bluefin). Other Linux distributions are not supported.
   - Windows: Ubuntu 26.04 in WSL2, with Windows interop on, and `winget`.
   - macOS (Apple Silicon or Intel): [Homebrew](https://brew.sh).
3. Put this repository at `~/dotfiles`. On Windows, put it inside WSL only.

## Install

| Platform | Run in | Command |
| --- | --- | --- |
| Bluefin | a host terminal | `~/dotfiles/scripts/install.sh` |
| Windows | Ubuntu 26.04 (WSL2) | `~/dotfiles/scripts/install.sh` |
| macOS | a terminal | `~/dotfiles/scripts/install.sh` |

Anything already at a link destination is renamed to `<name>.bak-YYYYMMDD-HHMMSS`.
The scripts install what is missing; they do not upgrade tools that are already installed.
Neovim downloads the Bamboo plugin the first time it starts.

### Bluefin: manual step

In Blur my Shell, enable application blur and add `org.wezfurlong.wezterm`.

## Updating on Windows

Windows machines only pull, never push. The WezTerm symlink counts as a local change
that can block a pull, so update with:

```bash
cd ~/dotfiles
git checkout -- wezterm/wezterm.lua
git pull
./scripts/install.sh
```

## Verified
- [ ] Linux (Bluefin)
- [ ] Windows (WSL)
- [ ] macOS
