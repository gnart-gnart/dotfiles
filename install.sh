#!/usr/bin/env bash
# Usage: bash install.sh
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
STAMP="$(date +%Y%m%d%H%M%S)"
export PATH="$HOME/.local/bin:$PATH"

log()  { printf '==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

detect_platform() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux)
      # Containers on WSL also report a Microsoft kernel, so check them first
      if [[ -e /run/.containerenv || -e /.dockerenv ]]; then
        echo container
      elif [[ -n ${WSL_DISTRO_NAME:-} ]] || grep -qi microsoft /proc/version 2>/dev/null; then
        echo wsl
      else
        echo linux
      fi ;;
    *) die "Unsupported OS: $(uname -s)" ;;
  esac
}

backup() {
  if [[ -e $1 || -L $1 ]]; then
    mv "$1" "$1.bak.$STAMP"
    log "Backed up $1 to $1.bak.$STAMP"
  fi
}

# link <source> <destination>
link() {
  [[ -L $2 && $(readlink "$2") == "$1" ]] && return 0
  mkdir -p "$(dirname "$2")"
  backup "$2"
  ln -s "$1" "$2"
  log "Linked $2 -> $1"
}

# copy <source> <destination>
copy() {
  cmp -s "$1" "$2" 2>/dev/null && return 0
  mkdir -p "$(dirname "$2")"
  backup "$2"
  cp "$1" "$2"
  log "Copied $2"
}

# ---- host tools ----

load_brew() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [[ -x $b ]]; then eval "$("$b" shellenv)"; return 0; fi
  done
  return 1
}

ensure_brew() {
  load_brew && return 0
  log "Installing Homebrew"
  local script
  script="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if sudo -n true 2>/dev/null; then
    NONINTERACTIVE=1 /bin/bash -c "$script"
  else
    /bin/bash -c "$script"
  fi
  load_brew || die "Homebrew not found after install"
}

brew_install() {
  local pkg
  for pkg in "$@"; do
    brew list --formula "$pkg" >/dev/null 2>&1 || brew install "$pkg"
  done
}

install_tools() {
  if [[ $PLATFORM == wsl ]]; then
    sudo apt-get update
    sudo apt-get install -y build-essential curl file git podman procps uidmap zsh
  fi
  ensure_brew
  have git || brew_install git
  have zsh || brew_install zsh
  brew_install neovim starship devcontainer
  if [[ $PLATFORM == macos ]]; then
    have podman || brew_install podman
    [[ -n $(podman machine list -q) ]] || podman machine init
  fi
  have podman || warn "podman not found. Install it before using dev."
}

# ---- tools (inside a devcontainer) ----

# fetch <url> <directory>: unpack a release tarball
fetch() {
  mkdir -p "$2"
  curl -fsSL "$1" | tar -xz -C "$2"
}

install_container_tools() {
  local sudo_cmd="" arch
  [[ $EUID -eq 0 ]] || sudo_cmd=sudo
  if ! { have zsh && have git && have curl; }; then
    have apt-get || die "Only Debian and Ubuntu based containers are supported"
    $sudo_cmd apt-get update
    $sudo_cmd apt-get install -y ca-certificates curl git zsh
  fi
  arch="$(uname -m)"
  if ! have nvim; then
    fetch "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${arch/aarch64/arm64}.tar.gz" "$HOME/.local/opt"
    link "$HOME/.local/opt/nvim-linux-${arch/aarch64/arm64}/bin/nvim" "$HOME/.local/bin/nvim"
  fi
  have starship || fetch "https://github.com/starship/starship/releases/latest/download/starship-${arch}-unknown-linux-musl.tar.gz" "$HOME/.local/bin"
}

link_tools() {
  link "$REPO/nvim" "$HOME/.config/nvim"
  link "$REPO/starship/starship.toml" "$HOME/.config/starship.toml"
  link "$REPO/zsh/zshrc" "$HOME/.zshrc"
  log "Installing Neovim plugins"
  nvim --headless +qa || warn "Plugin install failed. Open nvim to retry."
}

set_login_shell() {
  local zsh_path
  zsh_path="$(command -v zsh)"
  [[ $(getent passwd "$(id -un)" | cut -d: -f7) == "$zsh_path" ]] && return 0
  sudo chsh -s "$zsh_path" "$(id -un)"
}

# ---- WezTerm ----

# lua_list <args...>
lua_list() {
  printf "{ "
  printf "'%s', " "$@"
  printf "}"
}

# write_local <file> <lua statements>
write_local() {
  printf 'return function(config, wezterm)\n%s\nend\n' "$2" > "$1"
}

# configure_wezterm <lua statements>
configure_wezterm() {
  local target="$HOME/.config/wezterm"
  backup "$HOME/.wezterm.lua"
  link "$REPO/wezterm/wezterm.lua" "$target/wezterm.lua"
  link "$REPO/wezterm/colors/bamboo-multiplex.toml" "$target/colors/bamboo-multiplex.toml"
  write_local "$target/local.lua" "$1"
}

install_wezterm_macos() {
  have wezterm || [[ -d /Applications/WezTerm.app ]] || brew install --cask wezterm
}

# Nightly AppImage, unpacked so it does not need FUSE
install_wezterm_linux() {
  have wezterm && return 0
  [[ $(uname -m) == x86_64 ]] || die "Install WezTerm manually on $(uname -m)"
  local app="$HOME/.local/opt/wezterm" tmp
  if [[ ! -x $app/AppRun ]]; then
    log "Installing WezTerm"
    tmp="$(mktemp -d)"
    curl -fL -o "$tmp/wezterm.AppImage" \
      https://github.com/wezterm/wezterm/releases/download/nightly/WezTerm-nightly-Ubuntu24.04.AppImage
    chmod +x "$tmp/wezterm.AppImage"
    (cd "$tmp" && ./wezterm.AppImage --appimage-extract >/dev/null)
    mkdir -p "$(dirname "$app")"
    backup "$app"
    mv "$tmp/squashfs-root" "$app"
    rm -rf "$tmp"
  fi
  "$app/AppRun" --version >/dev/null || warn "WezTerm failed to start"
  link "$app/AppRun" "$HOME/.local/bin/wezterm"

  local data="${XDG_DATA_HOME:-$HOME/.local/share}"
  mkdir -p "$data/applications"
  cat > "$data/applications/org.wezfurlong.wezterm.desktop" <<DESKTOP
[Desktop Entry]
Name=WezTerm
Exec=$app/AppRun
Icon=$app/org.wezfurlong.wezterm.png
Type=Application
Categories=System;TerminalEmulator;
DESKTOP
}

install_wezterm_windows() {
  if ! have winget.exe; then
    warn "winget.exe not found. Install WezTerm on Windows manually."
  elif ! winget.exe list -e --id wez.wezterm >/dev/null 2>&1; then
    winget.exe install -e --id wez.wezterm || warn "WezTerm install failed. Install it on Windows manually."
  fi
}

windows_home() {
  local cmd profile
  cmd="$(command -v cmd.exe || echo /mnt/c/Windows/System32/cmd.exe)"
  profile="$(cd /mnt/c 2>/dev/null; "$cmd" /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')"
  [[ -n $profile ]] || die "Could not read %USERPROFILE%. Is WSL interop enabled?"
  wslpath -u "$profile"
}

configure_wezterm_windows() {
  local win_home win_dir
  win_home="$(windows_home)"
  win_dir="$win_home/.config/wezterm"

  # .wezterm.lua takes priority over .config/wezterm
  backup "$win_home/.wezterm.lua"
  copy "$REPO/wezterm/wezterm.lua" "$win_dir/wezterm.lua"
  copy "$REPO/wezterm/colors/bamboo-multiplex.toml" "$win_dir/colors/bamboo-multiplex.toml"
  write_local "$win_dir/local.lua" "  local domains = wezterm.default_wsl_domains()
  for _, d in ipairs(domains) do d.default_cwd = '~' end
  config.wsl_domains = domains
  config.default_domain = 'WSL:${WSL_DISTRO_NAME:-Ubuntu}'"
  link "$win_dir" "$HOME/.config/wezterm"
}

main() {
  [[ $# -eq 0 ]] || die "Usage: bash install.sh"
  PLATFORM="$(detect_platform)"
  log "Platform: $PLATFORM"

  if [[ $PLATFORM == container ]]; then
    install_container_tools
    link_tools
    return
  fi

  [[ $EUID -ne 0 ]] || die "Do not run as root"
  install_tools
  case $PLATFORM in
    wsl)
      install_wezterm_windows
      configure_wezterm_windows ;;
    macos)
      install_wezterm_macos
      configure_wezterm "  config.default_prog = $(lua_list "$(command -v zsh)" -l)" ;;
    linux)
      install_wezterm_linux
      configure_wezterm "  config.default_prog = $(lua_list "$(command -v zsh)" -l)" ;;
  esac
  chmod +x "$REPO/bin/dev"
  link "$REPO/bin/dev" "$HOME/.local/bin/dev"
  link_tools
  [[ $PLATFORM != wsl ]] || set_login_shell

  log "Done. Restart WezTerm."
}

main "$@"
