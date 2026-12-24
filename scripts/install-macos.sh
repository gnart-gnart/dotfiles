#!/usr/bin/env bash
# macOS, Apple Silicon or Intel. Must run on the system Bash 3.2.
set -euo pipefail

# shellcheck source=link.sh
. "$(cd "$(dirname "$0")" && pwd)/link.sh"

[ "$(uname -s)" = "Darwin" ] || die "this installer is for macOS"

# Checks come first: nothing is changed until they all pass
[ -d /Applications/WezTerm.app ] || [ -d "$HOME/Applications/WezTerm.app" ] ||
  die "WezTerm is not installed. Download it from https://wezterm.org/install/macos.html"
require_checkout

brew_bin=""
for candidate in "$(command -v brew || true)" /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [ -n "$candidate" ] && [ -x "$candidate" ]; then
    brew_bin="$candidate"
    break
  fi
done
[ -n "$brew_bin" ] || die "Homebrew is required. Install it from https://brew.sh and run this again."
eval "$("$brew_bin" shellenv)"

brew list --formula neovim >/dev/null 2>&1 || brew install neovim
install_starship
install_leaf
brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1 ||
  brew install --cask font-jetbrains-mono-nerd-font

link_common
link_path "$DOTFILES/wezterm" "$HOME/.config/wezterm"

echo "Done."
