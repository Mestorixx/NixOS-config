#!/usr/bin/env bash
set -Eeuo pipefail

HOST="chungie-laptop"
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOST_DIR="$REPO_DIR/hosts/$HOST"
HARDWARE_FILE="$HOST_DIR/hardware-configuration.nix"
TMP_DIR=""

usage() {
  cat <<'EOF'
Usage: sudo ./install.sh [--no-hardware-refresh]

Apply this repository to an already-installed NixOS system.

Options:
  --no-hardware-refresh  Keep the hardware-configuration.nix in this repository.
  -h, --help             Show this help.

The script does not partition, format, or erase disks.
EOF
}

REFRESH_HARDWARE=1
while (($#)); do
  case "$1" in
    --no-hardware-refresh) REFRESH_HARDWARE=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if (( EUID != 0 )); then
  echo "Run this script with sudo: sudo ./install.sh" >&2
  exit 1
fi

if [[ ! -f "$REPO_DIR/flake.nix" || ! -d "$HOST_DIR" ]]; then
  echo "Could not find the flake or host configuration in: $REPO_DIR" >&2
  exit 1
fi

if ! command -v nix >/dev/null 2>&1 || ! command -v nixos-rebuild >/dev/null 2>&1; then
  echo "Nix and nixos-rebuild must be available. Run this from an installed NixOS system." >&2
  exit 1
fi

cleanup() {
  if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then
    rm -rf "$TMP_DIR"
  fi
}
trap cleanup EXIT

if (( REFRESH_HARDWARE )); then
  if [[ -f /etc/nixos/hardware-configuration.nix ]]; then
    HARDWARE_SOURCE="/etc/nixos/hardware-configuration.nix"
  else
    TMP_DIR="$(mktemp -d)"
    echo "No /etc/nixos/hardware-configuration.nix found; generating hardware configuration..."
    nixos-generate-config --root / --dir "$TMP_DIR"
    HARDWARE_SOURCE="$TMP_DIR/hardware-configuration.nix"
  fi

  if [[ ! -s "$HARDWARE_SOURCE" ]]; then
    echo "Generated hardware configuration is missing or empty." >&2
    exit 1
  fi

  if [[ -f "$HARDWARE_FILE" ]]; then
    BACKUP="$HARDWARE_FILE.backup.$(date +%Y%m%d-%H%M%S)"
    cp -a "$HARDWARE_FILE" "$BACKUP"
    echo "Previous hardware configuration backed up to: $BACKUP"
  fi

  install -m 0644 "$HARDWARE_SOURCE" "$HARDWARE_FILE"

  if [[ -n "${SUDO_USER:-}" ]]; then
    chown "$SUDO_USER:$(id -gn "$SUDO_USER")" "$HARDWARE_FILE"
  fi
fi

export NIX_CONFIG="experimental-features = nix-command flakes"

echo "Checking flake evaluation..."
nix flake check --no-write-lock-file --show-trace "$REPO_DIR"

echo "Applying NixOS configuration..."
nixos-rebuild switch --flake "$REPO_DIR#$HOST" --show-trace

echo "NixOS configuration applied successfully."
