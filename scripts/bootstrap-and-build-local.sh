#!/usr/bin/env bash
set -euo pipefail

PKGS=(
  "xorg-x11-proto-devel"
  "libpciaccess"
  "xorg-x11-server"
  "xorg-x11-drv-libinput"
)

OUT_DIR="${PWD}/srpms"
mkdir -p .copr scripts "$OUT_DIR"

for pkg in "${PKGS[@]}"; do
  mkdir -p "$pkg"
done

echo "=== Fetching sources and building local SRPMs ==="
for pkg in "${PKGS[@]}"; do
  spec="${pkg}/${pkg}.spec"
  if [[ ! -f "$spec" ]]; then
    echo "Skipping ${pkg}: ${spec} not found yet."
    continue
  fi
  echo "--- ${pkg} ---"
  spectool -g -C "$pkg" "$spec"
  rpmbuild -bs "$spec" \
    --define "_sourcedir ${PWD}/${pkg}" \
    --define "_specdir ${PWD}/${pkg}" \
    --define "_srcrpmdir ${OUT_DIR}"
done

echo "Done. SRPMs are in: ${OUT_DIR}"

