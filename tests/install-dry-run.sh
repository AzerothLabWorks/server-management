#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_home="$(mktemp -d)"
tmp_repo="$(mktemp -d)"

cleanup() {
    rm -rf "$tmp_home" "$tmp_repo"
}
trap cleanup EXIT

mkdir -p "$tmp_repo/bin" "$tmp_repo/install"
cp "$ROOT/bin/server" "$tmp_repo/bin/server"
cp "$ROOT/install/install.sh" "$tmp_repo/install/install.sh"

HOME="$tmp_home" \
SHELL=/bin/bash \
SERVER_MANAGEMENT_REPO_URL="file://$tmp_repo" \
bash "$ROOT/install/install.sh"

test -x "$tmp_home/.local/bin/server"
grep -q "AzerothLabWorks/server-management" "$tmp_home/.bashrc"
grep -q '\$HOME/.local/bin' "$tmp_home/.bashrc"

echo "installer dry-run passed"
