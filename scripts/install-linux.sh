#!/usr/bin/env bash
# Bluefin only. Never uses rpm-ostree.
set -euo pipefail

# shellcheck source=link.sh
. "$(cd "$(dirname "$0")" && pwd)/link.sh"

is_bluefin() {
  grep -Eqi '^(ID|VARIANT_ID)="?bluefin' /etc/os-release 2>/dev/null ||
    grep -Eqi '"image-name": *"bluefin' /usr/share/ublue-os/image-info.json 2>/dev/null
}

is_bluefin || die "only Bluefin is supported; other Linux distributions are out of scope"

# Checks come first: nothing is changed until they all pass
flatpak info org.wezfurlong.wezterm >/dev/null 2>&1 ||
  die "WezTerm is not installed. Install it with: flatpak install flathub org.wezfurlong.wezterm"
require_checkout

if ! command -v brew >/dev/null 2>&1; then
  [ -x /home/linuxbrew/.linuxbrew/bin/brew ] || die "Homebrew not found; Bluefin normally ships it"
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

brew_formula() { brew list --formula "$1" >/dev/null 2>&1 || brew install "$1"; }

command -v zsh >/dev/null 2>&1 || brew install zsh
command -v git >/dev/null 2>&1 || brew install git
command -v curl >/dev/null 2>&1 || brew install curl
brew_formula neovim
command -v wl-copy >/dev/null 2>&1 || brew install wl-clipboard

install_starship
install_leaf

brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1 ||
  brew install --cask font-jetbrains-mono-nerd-font

link_common
link_path "$DOTFILES/wezterm" "$HOME/.config/wezterm"

echo "Done. Manual step: in Blur my Shell, enable application blur and add org.wezfurlong.wezterm."
