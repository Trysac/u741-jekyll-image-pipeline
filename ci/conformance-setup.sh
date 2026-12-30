#!/usr/bin/env bash
set -euo pipefail

# Install ImageMagick for conformance tests if not already available.
if command -v convert >/dev/null 2>&1; then
  echo "ImageMagick already installed"
  exit 0
fi

if command -v apt-get >/dev/null 2>&1; then
  echo "Installing ImageMagick via apt-get"
  sudo apt-get update
  sudo apt-get install -y imagemagick
else
  echo "Error: cannot install ImageMagick automatically on this system" >&2
  exit 1
fi
