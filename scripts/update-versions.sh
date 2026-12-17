#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:-xorg-26.1}"
DO_PUSH="${DO_PUSH:-0}"     # Set DO_PUSH=1 to auto-commit & push
DO_BUILD="${DO_BUILD:-0}"   # Set DO_BUILD=1 to run build-all.sh if anything changed
PACKAGER="${PACKAGER:-Filipe Rosset <rosset.filipe@gmail.com>}"

# Format: "spec_dir|upstream_url|tarball_prefix"
TARGETS=(
  "xorg-x11-proto-devel|https://www.x.org/pub/individual/proto/|xorgproto-"
  "libpciaccess|https://www.x.org/pub/individual/lib/|libpciaccess-"
  "xorg-x11-server|https://www.x.org/pub/individual/xserver/|xorg-server-"
  "xorg-x11-drv-libinput|https://www.x.org/pub/individual/driver/|xf86-input-libinput-"
)

UPDATED=0
DATE_STR="$(LC_ALL=C date '+%a %b %d %Y')"

get_latest_version() {
  local url="$1"
  local prefix="$2"
  curl -fsSL "$url" \
    | grep -oE "${prefix}[0-9]+(\.[0-9]+)*\.tar\.xz" \
    | sed -E "s/^${prefix}//; s/\.tar\.xz$//" \
    | sort -V \
    | tail -n 1
}

for entry in "${TARGETS[@]}"; do
  IFS="|" read -r pkg url prefix <<< "$entry"
  spec="${pkg}/${pkg}.spec"
  [[ -f "$spec" ]] || continue

  cur_ver="$(awk '/^Version:/ {print $2; exit}' "$spec")"
  latest_ver="$(get_latest_version "$url" "$prefix" || true)"

  if [[ -z "$latest_ver" ]]; then
    echo "[WARN] Could not determine upstream version for ${pkg}"
    continue
  fi

  if [[ "$cur_ver" == "$latest_ver" ]]; then
    echo "[OK] ${pkg}: already at ${cur_ver}"
    continue
  fi

  echo "[UPDATE] ${pkg}: ${cur_ver} -> ${latest_ver}"
  sed -i -E "s/^(Version:[[:space:]]+).*/\1${latest_ver}/" "$spec"
  sed -i -E "s/^(Release:[[:space:]]+)[0-9]+/\11/" "$spec"

  # Prepend changelog entry right after %changelog
  sed -i "/^%changelog/a * ${DATE_STR} ${PACKAGER} - ${latest_ver}-1\n- Update to ${latest_ver}\n" "$spec"
  UPDATED=1
done

if [[ "$UPDATED" -eq 0 ]]; then
  echo "No updates needed."
  exit 0
fi

if [[ "$DO_PUSH" -eq 1 ]]; then
  git add .
  git commit -m "chore: bump Xorg stack packages to latest upstream versions"
  git push
fi

if [[ "$DO_BUILD" -eq 1 ]]; then
  ./scripts/build-all.sh "$PROJECT"
else
  echo "Specs updated. Review with 'git diff', push, then run ./scripts/build-all.sh ${PROJECT}"
fi

