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
    brew install --cask ghostty font-maple-mono-nf
  fi
else
  echo "Homebrew not found. Install it from https://brew.sh and re-run." >&2
  exit 1
fi

# Maple Mono NF on Linux (not in Homebrew): download into ~/.local/share/fonts
if [ "$OS" = linux ] && ! fc-list | grep -qi "Maple Mono NF"; then
  FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/MapleMonoNF"
  TMP="$(mktemp -d)"
  echo "Installing Maple Mono NF -> $FONT_DIR"
  if curl -fsSL -o "$TMP/maple.zip" "https://github.com/subframe7536/maple-font/releases/latest/download/MapleMono-NF.zip" \
     && unzip -qo "$TMP/maple.zip" -d "$TMP/maple"; then
    mkdir -p "$FONT_DIR"
    find "$TMP/maple" -name '*.ttf' -exec cp {} "$FONT_DIR/" \;
    fc-cache -f "$FONT_DIR"
  else
    echo "warning: Maple Mono NF download failed; install it manually." >&2
  fi
  rm -rf "$TMP"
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
if [ "$OS" = linux ]; then
  # Ghostty 1.3+ reads config.ghostty (Bluefin ships one); the shared config pulls in config.linux.
  link "$DOTFILES/ghostty/config"      "$CONFIG/ghostty/config.ghostty"
  link "$DOTFILES/ghostty/config.linux" "$CONFIG/ghostty/config.linux"
else
  link "$DOTFILES/ghostty/config"      "$CONFIG/ghostty/config"
fi

# macOS Ghostty prefers its Application Support path when it exists.
if [ "$OS" = macos ]; then
  MAC_GHOSTTY="$HOME/Library/Application Support/com.mitchellh.ghostty/config"
  [ -e "$MAC_GHOSTTY" ] || [ -L "$MAC_GHOSTTY" ] && link "$DOTFILES/ghostty/config" "$MAC_GHOSTTY"
fi

# Linux: Homebrew's zsh isn't in /etc/shells, so chsh fails. Start zsh from ~/.bashrc instead.
if [ "$OS" = linux ] && ! grep -q "dotfiles: exec zsh" "$HOME/.bashrc" 2>/dev/null; then
  cat >> "$HOME/.bashrc" <<'BASHRC'

# dotfiles: exec zsh (interactive shells only, not `bash -c`)
if [[ $- == *i* && -z ${ZSH_VERSION:-} && -z ${BASH_EXECUTION_STRING:-} ]]; then
  if command -v zsh >/dev/null; then exec zsh; fi
fi
BASHRC
  echo "bashrc  added zsh launcher to ~/.bashrc"
fi

# Report missing tools
for t in zsh starship nvim ghostty git; do
  command -v "$t" >/dev/null || echo "note: '$t' not found in PATH (install it separately)"
done
echo "Done. Install Maple Mono and restart your terminal."
