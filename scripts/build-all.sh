#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:-xorg-26.1}"
PKGS=(
  "xorg-x11-proto-devel"
  "libpciaccess"
  "xorg-x11-server"
  "xorg-x11-drv-libinput"
)

echo "=== Triggering ordered Copr rebuilds in project: ${PROJECT} ==="
for pkg in "${PKGS[@]}"; do
  echo ">>> Building ${pkg}..."
  copr-cli build-package "$PROJECT" --name "$pkg"
done

echo "=== All 4 packages finished successfully ==="

