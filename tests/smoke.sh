#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER="$ROOT/bin/server"

bash -n "$SERVER"
bash -n "$ROOT/install/install.sh"
bash -n "$ROOT/tests/install-dry-run.sh"
bash -n "$ROOT/tests/multi-server.sh"

version_output="$("$SERVER" version)"
help_output="$("$SERVER" help)"
config_output="$("$SERVER" config)"

grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' <<< "$version_output"
grep -q 'Usage: server' <<< "$help_output"
grep -q 'Config file:' <<< "$config_output"

bash "$ROOT/tests/multi-server.sh"

echo "smoke checks passed"
