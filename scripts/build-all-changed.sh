#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:-xorg-26.1}"
PKGS=(
  "xorg-x11-proto-devel"
  "libpciaccess"
  "xorg-x11-server"
  "xorg-x11-drv-libinput"
)

show_chroot_status() {
  local build_id="$1"
  echo ""
  echo "=== Per-chroot status for build ${build_id} ==="

  if ! command -v jq >/dev/null 2>&1; then
    echo "[WARN] 'jq' not installed. Install with 'sudo dnf install -y jq' for formatted status."
    return
  fi

  local api_json
  api_json="$(curl -sS "https://copr.fedorainfracloud.org/api_3/build-chroot/list?build_id=${build_id}")"

  echo "$api_json" \
    | jq -r '.items[] | "\(.name)\t\(.state)"' \
    | column -t

  local failed_logs
  failed_logs="$(echo "$api_json" \
    | jq -r '.items[] | select(.state == "failed") | "  - \(.name): \(.result_url)builder-live.log"')"

  if [[ -n "$failed_logs" ]]; then
    echo ""
    echo "=== Failed chroot logs ==="
    echo "$failed_logs"
  fi
}

get_local_vr() {
  local spec="$1"
  local ver rel
  ver="$(awk '/^Version:/ {print $2; exit}' "$spec")"
  rel="$(awk '/^Release:/ {print $2; exit}' "$spec" | sed -E 's/%\{\?dist\}//g')"
  echo "${ver}-${rel}"
}

should_build_pkg() {
  local pkg="$1"
  local spec="${pkg}/${pkg}.spec"

  if [[ ! -f "$spec" ]]; then
    echo "[SKIP] ${pkg}: ${spec} not found." >&2
    return 1
  fi

  local local_vr
  local_vr="$(get_local_vr "$spec")"

  # Query Copr for the latest build state and version of this package
  local pkg_json
  pkg_json="$(copr-cli list-packages "$PROJECT" --with-latest-build 2>/dev/null || echo '[]')"

  local latest_state latest_ver
  latest_state="$(echo "$pkg_json" | jq -r --arg p "$pkg" '.[] | select(.name == $p) | .latest_build.state // "none"')"
  latest_ver="$(echo "$pkg_json" | jq -r --arg p "$pkg" '.[] | select(.name == $p) | .latest_build.source_package.version // "none"')"

  if [[ "$latest_state" == "none" || -z "$latest_state" ]]; then
    echo "[BUILD] ${pkg}: no previous build found in Copr (local: ${local_vr})" >&2
    return 0
  fi

  if [[ "$latest_state" != "succeeded" ]]; then
    echo "[BUILD] ${pkg}: latest Copr build state is '${latest_state}' (local: ${local_vr})" >&2
    return 0
  fi

  # Strip dist tag (e.g., .fc45, .el10) from Copr's pkg_version before comparing
  local copr_vr
  copr_vr="$(echo "$latest_ver" | sed -E 's/\.(fc[0-9]+|el[0-9]+)$//')"

  if [[ "$copr_vr" != "$local_vr" ]]; then
    echo "[BUILD] ${pkg}: version changed (${copr_vr} -> ${local_vr})" >&2
    return 0
  fi

  echo "[SKIP] ${pkg}: already succeeded at ${latest_ver}" >&2
  return 1
}

if ! command -v jq >/dev/null 2>&1; then
  echo "[ERROR] 'jq' is required. Install with: sudo dnf install -y jq"
  exit 1
fi

echo "=== Checking & building Copr project: ${PROJECT} ==="
BUILT_ANY=0

for pkg in "${PKGS[@]}"; do
  echo ""
  if ! should_build_pkg "$pkg"; then
    continue
  fi

  BUILT_ANY=1
  echo ">>> Building ${pkg}..."
  tmp_log="$(mktemp)"

  set +e
  copr-cli build-package "$PROJECT" --name "$pkg" 2>&1 | tee "$tmp_log"
  rc="${PIPESTATUS[0]}"
  set -e

  if [[ "$rc" -ne 0 ]]; then
    echo ""
    echo "[ERROR] Build failed for ${pkg} (exit code ${rc})."
    build_id="$(grep -oE 'Created builds: [0-9]+' "$tmp_log" | awk '{print $3}' | tail -n 1 || true)"
    rm -f "$tmp_log"

    if [[ -n "$build_id" ]]; then
      show_chroot_status "$build_id"
    else
      echo "[WARN] Could not parse build ID from copr-cli output."
    fi
    exit "$rc"
  fi

  rm -f "$tmp_log"
done

echo ""
if [[ "$BUILT_ANY" -eq 0 ]]; then
  echo "=== Everything is up to date and green in ${PROJECT} ==="
else
  echo "=== All needed builds finished successfully ==="
fi

