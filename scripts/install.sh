#!/usr/bin/env bash
# Detects the OS and runs the matching installer.
set -euo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"

case "$(uname -s)" in
  Darwin) exec "$dir/install-macos.sh" ;;
  Linux)
    if grep -qi microsoft /proc/sys/kernel/osrelease; then
      exec "$dir/install-wsl.sh"
    fi
    exec "$dir/install-linux.sh"
    ;;
  *)
    echo "error: unsupported operating system: $(uname -s)" >&2
    exit 1
    ;;
esac
