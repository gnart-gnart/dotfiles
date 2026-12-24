# dotfiles

WezTerm, zsh, Neovim and Starship with the Bamboo Multiplex theme.

| Host | WezTerm runs on | zsh, Neovim, Starship run in |
|---|---|---|
| Windows | Windows | WSL Ubuntu |
| Bluefin | Bluefin | nsl Ubuntu |
| macOS | macOS | Lima Ubuntu |

Existing configs are renamed to `*.bak.<timestamp>`. Keep the clone where it is; configs link into it.

## Windows work laptop

1. In PowerShell: `wsl --install -d Ubuntu-26.04`
2. In Ubuntu (not under `/mnt/c`):

   ```sh
   git clone https://github.com/<user>/dotfiles.git ~/dotfiles
   bash ~/dotfiles/install.sh
   ```

3. Open WezTerm from the Start menu.

## Bluefin

1. In Control Center, turn on Game Mode, Developer Mode and WSL Mode. Reboot or log out when asked. WSL Mode may need to be turned on again afterwards.
2. In a host terminal:

   ```sh
   git clone https://github.com/<user>/dotfiles.git ~/dotfiles
   bash ~/dotfiles/install.sh
   ```

3. Open WezTerm.

## macOS

1. Install [Homebrew](https://brew.sh).
2. ```sh
   git clone https://github.com/<user>/dotfiles.git ~/dotfiles
   bash ~/dotfiles/install.sh
   ```
3. Open WezTerm.

## Options

| Option | Effect |
|---|---|
| `bash install.sh --native` | Bluefin/macOS: no VM, install tools on the host |
| `UBUNTU_VERSION=24.04 bash install.sh` | VM version, used only when creating it |

## Usage

| Key | Action |
|---|---|
| `Ctrl+Shift+H` | Host shell tab |
| `Ctrl+Shift+D` / `Ctrl+Shift+E` | Split right / down |
| `Ctrl+Shift+Arrow` | Switch pane |
| `Space w` / `Space q` / `Space e` (Neovim) | Save / quit / file explorer |

- The VM has its own home. Set up Git credentials there and keep projects there.
- Host files: `/mnt/host/...` (Bluefin), `/Users/...` (macOS), `/mnt/c/...` (Windows).
- Machine-specific shell settings: `~/.zshrc.local`.
- In Neovim on Bluefin/macOS, paste host text with `Ctrl+Shift+V`.
- On Windows, rerun `install.sh` after changing `wezterm/`. Edits to the Windows copy are replaced.

## Update

- Configs: `git pull`
- Packages: `brew upgrade` and `sudo apt upgrade`
- Neovim plugins: `:lua vim.pack.update()`, then `:write`
- WezTerm on Bluefin: `rm -rf ~/.local/opt/wezterm`, then rerun `install.sh`
