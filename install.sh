#!/usr/bin/env bash
# Symlink dotfiles into place. Works on macOS and Linux.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

case "$(uname -s)" in
  Darwin) OS=macos ;;
  Linux)  OS=linux ;;
  *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
echo "Detected: $OS"

# Install CLI tools with Homebrew (macOS and Linux)
if ! command -v brew >/dev/null; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && break
  done
fi
if command -v brew >/dev/null; then
  brew install git zsh neovim starship
  if [ "$OS" = macos ]; then
    brew install --cask ghostty font-jetbrains-mono-nerd-font
  else
    echo "note: install Ghostty and a Nerd Font on Linux separately (not in Homebrew)."
  fi
else
  echo "Homebrew not found. Install it from https://brew.sh and re-run." >&2
  exit 1
fi

link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $dest"; return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP"
    mv "$dest" "$BACKUP/"
    echo "backup  $dest -> $BACKUP/"
  fi
  ln -s "$src" "$dest"
  echo "link    $dest -> $src"
}

link "$DOTFILES/zsh/.zshrc"          "$HOME/.zshrc"
link "$DOTFILES/starship/starship.toml" "$CONFIG/starship.toml"
link "$DOTFILES/nvim"                "$CONFIG/nvim"
link "$DOTFILES/ghostty/config"      "$CONFIG/ghostty/config"

# macOS Ghostty prefers its Application Support path when it exists.
if [ "$OS" = macos ]; then
  MAC_GHOSTTY="$HOME/Library/Application Support/com.mitchellh.ghostty/config"
  [ -e "$MAC_GHOSTTY" ] || [ -L "$MAC_GHOSTTY" ] && link "$DOTFILES/ghostty/config" "$MAC_GHOSTTY"
fi

# Report missing tools
for t in zsh starship nvim ghostty git; do
  command -v "$t" >/dev/null || echo "note: '$t' not found in PATH (install it separately)"
done
echo "Done. Install a Nerd Font (e.g. JetBrainsMono Nerd Font) and restart your terminal."
