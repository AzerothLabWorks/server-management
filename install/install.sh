#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${SERVER_MANAGEMENT_REPO_URL:-https://raw.githubusercontent.com/AzerothLabWorks/server-management/main}"
INSTALL_DIR="${SERVER_INSTALL_DIR:-$HOME/.local/bin}"
SCRIPT_URL="$REPO_URL/bin/server"
TARGET="$INSTALL_DIR/server"

have() {
    command -v "$1" >/dev/null 2>&1
}

download() {
    local url="$1"
    local target="$2"

    if have curl; then
        curl -fsSL "$url" -o "$target"
    elif have wget; then
        wget -qO "$target" "$url"
    else
        echo "ERROR: install curl or wget, then run this installer again." >&2
        exit 1
    fi
}

mkdir -p "$INSTALL_DIR"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

download "$SCRIPT_URL" "$tmp"
install -m 0755 "$tmp" "$TARGET"

profile_hint=""
case ":$PATH:" in
    *":$INSTALL_DIR:"*) ;;
    *)
        profile_hint=" Add this to your shell profile: export PATH=\"$INSTALL_DIR:\$PATH\""
        ;;
esac

echo "Installed server to $TARGET"
echo "Run: server help"
if [[ -n "$profile_hint" ]]; then
    echo "$profile_hint"
fi
