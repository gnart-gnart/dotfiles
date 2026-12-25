#!/usr/bin/env bash
# Symlink dotfiles into place. Works on macOS and Linux.
set -euo pipefail

REPO_URL="https://github.com/gnart-gnart/dotfiles"
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Run without a clone (e.g. downloaded alone): fetch the repo tarball into ~/dotfiles and re-run from there.
if [ ! -f "$DOTFILES/zsh/.zshrc" ]; then
  TARGET="${DOTFILES_DIR:-$HOME/dotfiles}"
  if [ -d "$TARGET/.git" ]; then
    git -C "$TARGET" pull --ff-only || true
  else
    echo "Downloading dotfiles -> $TARGET"
    mkdir -p "$TARGET"
    curl -fsSL "$REPO_URL/archive/refs/heads/main.tar.gz" | tar -xz --strip-components=1 -C "$TARGET"
  fi
  exec bash "$TARGET/install.sh"
fi
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

case "$(uname -s)" in
  Darwin) OS=macos ;;
  Linux)  OS=linux ;;
  *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
WSL=0
if [ "$OS" = linux ] && grep -qi microsoft /proc/version 2>/dev/null; then WSL=1; fi
echo "Detected: $OS$([ "$WSL" = 1 ] && echo ' (WSL)')"

# WSL (Ubuntu): base packages and Homebrew. Fonts and the terminal live on the Windows side.
if [ "$WSL" = 1 ]; then
  if command -v apt-get >/dev/null; then
    sudo apt-get update -y
    sudo apt-get install -y build-essential procps curl file git unzip gnupg
  fi
  if ! command -v brew >/dev/null && [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
fi

# Install CLI tools with Homebrew (macOS and Linux)
if ! command -v brew >/dev/null; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && break
  done
fi
if command -v brew >/dev/null; then
  brew install git zsh neovim starship tree-sitter-cli
  if [ "$OS" = macos ]; then
    brew install --cask ghostty font-maple-mono-nf
  fi
else
  echo "Homebrew not found. Install it from https://brew.sh and re-run." >&2
  exit 1
fi

# Maple Mono NF on Linux (not in Homebrew): download into ~/.local/share/fonts
if [ "$OS" = linux ] && [ "$WSL" = 0 ] && ! grep -qi "Maple Mono NF" <(fc-list); then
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
if [ "$WSL" = 1 ]; then
  : # Windows Terminal replaces Ghostty; its settings are applied by windows/install.ps1
elif [ "$OS" = linux ]; then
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
if [ "$OS" = linux ] && [ "$WSL" = 0 ] && ! grep -q "dotfiles: exec zsh" "$HOME/.bashrc" 2>/dev/null; then
  cat >> "$HOME/.bashrc" <<'BASHRC'

# dotfiles: exec zsh (interactive shells only, not `bash -c`)
if [[ $- == *i* && -z ${ZSH_VERSION:-} && -z ${BASH_EXECUTION_STRING:-} ]]; then
  if command -v zsh >/dev/null; then exec zsh; fi
fi
BASHRC
  echo "bashrc  added zsh launcher to ~/.bashrc"
fi

# Report missing tools
for t in zsh starship nvim git $([ "$WSL" = 1 ] || echo ghostty); do
  command -v "$t" >/dev/null || echo "note: '$t' not found in PATH (install it separately)"
done
echo "Done. Restart your terminal."
