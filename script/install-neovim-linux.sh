#!/usr/bin/env bash

set -euo pipefail

VERSION="0.12.5"
# neovim/neovim-releases builds against glibc 2.17, so the binary also runs on
# older distros (e.g. Ubuntu 20.04) that the official glibc 2.34 build rejects.
BASE_URL="https://github.com/neovim/neovim-releases/releases/download/v$VERSION"

case "$(uname -m)" in
  x86_64)
    ARCHIVE="nvim-linux-x86_64.tar.gz"
    SHA256="9e4a0e9c2aebbcf1eb5f6cdf645b460c9249f517650d0191170f9f152ecfd721"
    ;;
  aarch64|arm64)
    ARCHIVE="nvim-linux-arm64.tar.gz"
    SHA256="b59063930b3ec62aed6257a4a388d33939c2d8804cce5723836659f7feef876c"
    ;;
  *)
    printf 'Unsupported Linux architecture: %s\n' "$(uname -m)" >&2
    exit 1
    ;;
esac

INSTALL_DIR="$HOME/.local/lib/nvim-$VERSION"
if "$INSTALL_DIR/bin/nvim" --version >/dev/null 2>&1; then
  mkdir -p "$HOME/.local/bin"
  ln -sfn "$INSTALL_DIR/bin/nvim" "$HOME/.local/bin/nvim"
  exit 0
fi

archive_path="$(mktemp "${TMPDIR:-/tmp}/nvim.XXXXXX.tar.gz")"
extract_dir="$(mktemp -d "${TMPDIR:-/tmp}/nvim.XXXXXX")"
trap 'rm -rf "$archive_path" "$extract_dir"' EXIT

curl --fail --location --show-error --silent \
  --proto '=https' --tlsv1.2 \
  "$BASE_URL/$ARCHIVE" \
  --output "$archive_path"
printf '%s  %s\n' "$SHA256" "$archive_path" | sha256sum --check --status

tar -xzf "$archive_path" -C "$extract_dir" --strip-components=1
mkdir -p "$HOME/.local/lib" "$HOME/.local/bin"
rm -rf "$INSTALL_DIR"
mv "$extract_dir" "$INSTALL_DIR"
ln -sfn "$INSTALL_DIR/bin/nvim" "$HOME/.local/bin/nvim"
