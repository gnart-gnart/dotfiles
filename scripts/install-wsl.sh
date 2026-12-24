#!/usr/bin/env bash
# Ubuntu 26.04 on WSL2. Also handles the Windows side (font and WezTerm config).
set -euo pipefail

# shellcheck source=link.sh
. "$(cd "$(dirname "$0")" && pwd)/link.sh"

# Run a Windows command from a Windows drive, so cmd.exe does not reject a WSL path
win() { (cd /mnt/c && cmd.exe /c "$@"); }

# Checks come first: nothing is changed until they all pass
grep -Eq 'microsoft-standard|WSL2' /proc/sys/kernel/osrelease || die "WSL2 is required"
(. /etc/os-release && [ "$ID" = "ubuntu" ] && [ "$VERSION_ID" = "26.04" ]) ||
  die "Ubuntu 26.04 is required"
command -v cmd.exe >/dev/null 2>&1 || die "cmd.exe not found; Windows interop must be enabled"
win where wezterm >/dev/null 2>&1 || [ -f "/mnt/c/Program Files/WezTerm/wezterm.exe" ] ||
  die "WezTerm is not installed on Windows. Install it with: winget install -e --id wez.wezterm"
require_checkout

missing=""
for pkg in zsh git curl; do
  dpkg -s "$pkg" >/dev/null 2>&1 || missing="$missing $pkg"
done
if [ -n "$missing" ]; then
  sudo apt-get update
  # shellcheck disable=SC2086
  sudo apt-get install -y $missing
fi

# Neovim from the official release tarball
case "$(uname -m)" in
  x86_64) nvim_name="nvim-linux-x86_64" ;;
  aarch64 | arm64) nvim_name="nvim-linux-arm64" ;;
  *) die "unsupported architecture: $(uname -m)" ;;
esac
nvim_dir="$HOME/.local/opt/$nvim_name"
if [ ! -x "$nvim_dir/bin/nvim" ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/nvim.tar.gz" \
    "https://github.com/neovim/neovim/releases/latest/download/$nvim_name.tar.gz"
  tar -xzf "$tmp/nvim.tar.gz" -C "$tmp"
  mkdir -p "$HOME/.local/opt"
  rm -rf "$nvim_dir"
  mv "$tmp/$nvim_name" "$nvim_dir"
fi
link_path "$nvim_dir/bin/nvim" "$HOME/.local/bin/nvim"

install_starship
install_leaf

font_id="DEVCOM.JetBrainsMonoNerdFont"
win winget list -e --id "$font_id" >/dev/null 2>&1 ||
  win winget install -e --id "$font_id"

link_common

# Windows WezTerm config: the real file lives in the Windows user directory
# and the repository's copy is a symlink to it
win_home="$(cd /mnt/c && cmd.exe /c 'echo %USERPROFILE%' | tr -d '\r')"
target="$(wslpath -u "$win_home")/.wezterm.lua"
source="$HOME/dotfiles/wezterm/wezterm.lua"

if [ -L "$source" ] && [ "$(readlink "$source")" = "$target" ]; then
  :
elif [ -L "$source" ]; then
  die "$source links somewhere else; restore it with: git checkout -- wezterm/wezterm.lua"
else
  if [ -e "$target" ] || [ -L "$target" ]; then
    cmp -s "$source" "$target" || backup "$target"
  fi
  cp "$source" "$target"
  ln -sfn "$target" "$source"
  echo "linked: $source -> $target"
fi

zsh_path="$(command -v zsh)"
if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" != "$zsh_path" ]; then
  chsh -s "$zsh_path"
fi

echo "Done."
