# dotfiles

WezTerm, zsh, Neovim and Starship with the Bamboo Multiplex theme.

WezTerm and your tools run on the host (WSL Ubuntu on Windows). Projects run in Podman devcontainers.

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

1. In a terminal:

   ```sh
   git clone https://github.com/<user>/dotfiles.git ~/dotfiles
   bash ~/dotfiles/install.sh
   ```

2. Open WezTerm.

## macOS

1. Install [Homebrew](https://brew.sh).
2. ```sh
   git clone https://github.com/<user>/dotfiles.git ~/dotfiles
   bash ~/dotfiles/install.sh
   ```
3. Open WezTerm.

## Devcontainers

```sh
dev                  # current directory
dev ~/code/project
dev --rebuild
```

`dev` starts the project's devcontainer, installs these configs in it and opens zsh. Projects without a devcontainer config use `devcontainer/devcontainer.json`. Debian and Ubuntu based images are supported.

- Source files are shared with the host. Anything else in the container is lost on rebuild.
- Run `git commit` and `git push` on the host, or set up credentials in the container.
- In Neovim inside a container, paste host text with `Ctrl+Shift+V`.
- Exit and rerun `dev` to pick up config changes.

## Usage

| Key | Action |
|---|---|
| `Ctrl+Shift+D` / `Ctrl+Shift+E` | Split right / down (opens a host shell) |
| `Ctrl+Shift+Arrow` | Switch pane |
| `Space w` / `Space q` / `Space e` (Neovim) | Save / quit / file explorer |

- Machine-specific shell settings: `~/.zshrc.local`.
- On Windows, keep projects in the Linux filesystem, and rerun `install.sh` after changing `wezterm/`. Edits to the Windows copy are replaced.

## Update

- Configs: `git pull`
- Packages: `brew upgrade` and `sudo apt upgrade`
- Neovim plugins: `:lua vim.pack.update()`, then `:write`
- WezTerm on Bluefin: `rm -rf ~/.local/opt/wezterm`, then rerun `install.sh`
