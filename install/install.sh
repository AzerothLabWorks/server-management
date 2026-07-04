#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${SERVER_MANAGEMENT_REPO_URL:-https://raw.githubusercontent.com/AzerothLabWorks/server-management/main}"
INSTALL_DIR="${SERVER_INSTALL_DIR:-$HOME/.local/bin}"
UPDATE_PROFILE="${SERVER_UPDATE_PROFILE:-1}"
SCRIPT_URL="$REPO_URL/bin/server"
TARGET="$INSTALL_DIR/server"
EXISTING_SERVER="$(command -v server 2>/dev/null || true)"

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

profile_file() {
    case "${SHELL:-}" in
        */zsh)
            printf '%s\n' "$HOME/.zshrc"
            ;;
        */bash)
            printf '%s\n' "$HOME/.bashrc"
            ;;
        *)
            printf '%s\n' "$HOME/.profile"
            ;;
    esac
}

path_contains_install_dir() {
    case ":$PATH:" in
        *":$INSTALL_DIR:"*) return 0 ;;
        *) return 1 ;;
    esac
}

update_shell_profile() {
    local profile="$1"
    local profile_install_dir="$INSTALL_DIR"

    if [[ "$INSTALL_DIR" == "$HOME/.local/bin" ]]; then
        profile_install_dir='$HOME/.local/bin'
    fi

    if [[ "$UPDATE_PROFILE" == "0" ]]; then
        echo "Skipped shell profile update because SERVER_UPDATE_PROFILE=0."
        echo "Add this manually if needed: export PATH=\"$profile_install_dir:\$PATH\""
        return 0
    fi

    mkdir -p "$(dirname "$profile")"
    touch "$profile"

    if grep -Fq "$INSTALL_DIR" "$profile" || grep -Fq "$profile_install_dir" "$profile"; then
        echo "Shell profile already references $INSTALL_DIR: $profile"
        return 0
    fi

    {
        echo
        echo "# Added by AzerothLabWorks/server-management"
        echo "export PATH=\"$profile_install_dir:\$PATH\""
    } >> "$profile"

    echo "Added $INSTALL_DIR to PATH in $profile"
    echo "Open a new terminal, or run: source \"$profile\""
}

mkdir -p "$INSTALL_DIR"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

if [[ -n "$EXISTING_SERVER" && "$EXISTING_SERVER" != "$TARGET" ]]; then
    echo "Existing server command found at $EXISTING_SERVER"
    echo "This installer will not modify that file."
    echo "The new version will be installed to $TARGET."
fi

download "$SCRIPT_URL" "$tmp"
install -m 0755 "$tmp" "$TARGET"

echo "Installed server to $TARGET"
if path_contains_install_dir; then
    echo "$INSTALL_DIR is already on PATH."
else
    update_shell_profile "$(profile_file)"
fi
echo "Run: server help"
