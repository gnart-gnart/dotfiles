#!/usr/bin/env bash
# Shared helpers. Sourced by the installers; must work on Bash 3.2.

DOTFILES="$HOME/dotfiles"
export PATH="$HOME/.local/bin:$PATH"

die() {
  echo "error: $*" >&2
  exit 1
}

require_checkout() {
  [ -f "$DOTFILES/scripts/link.sh" ] || die "this repository must be checked out at $DOTFILES"
}

# Rename an existing file, directory or link to <name>.bak-YYYYMMDD-HHMMSS
backup() {
  local path="$1" name
  name="$path.bak-$(date +%Y%m%d-%H%M%S)"
  while [ -e "$name" ] || [ -L "$name" ]; do
    sleep 1
    name="$path.bak-$(date +%Y%m%d-%H%M%S)"
  done
  mv "$path" "$name"
  echo "backed up: $path -> $name"
}

# link_path <target> <link>
link_path() {
  local target="$1" link="$2"
  if [ -L "$link" ] && [ "$link" -ef "$target" ]; then
    return 0
  fi
  if [ -e "$link" ] || [ -L "$link" ]; then
    backup "$link"
  fi
  mkdir -p "$(dirname "$link")"
  ln -s "$target" "$link"
  echo "linked: $link -> $target"
}

# Links used on every platform. Leaf reads $XDG_CONFIG_HOME/leaf, or
# ~/.config/leaf, on both Linux and macOS (Leaf src/config.rs, config_path).
link_common() {
  link_path "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
  link_path "$DOTFILES/nvim" "$HOME/.config/nvim"
  link_path "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"
  link_path "$DOTFILES/leaf" "${XDG_CONFIG_HOME:-$HOME/.config}/leaf"
}

install_starship() {
  command -v starship >/dev/null 2>&1 && return 0
  curl -sS https://starship.rs/install.sh | sh -s -- -y
}

install_leaf() {
  command -v leaf >/dev/null 2>&1 && return 0
  curl -fsSL https://raw.githubusercontent.com/RivoLink/leaf/main/scripts/install.sh | sh
}
