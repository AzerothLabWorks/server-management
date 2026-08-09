#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_root="$(mktemp -d)"
trap 'rm -rf "$tmp_root"' EXIT

home="$tmp_root/home"
fake_bin="$tmp_root/bin"
wotlk="$tmp_root/wotlk"
legion="$tmp_root/legion"
docker_log="$tmp_root/docker.log"
mkdir -p "$home/.config/server-management" "$fake_bin" "$wotlk" "$legion/scripts"
touch "$wotlk/docker-compose.yml" "$wotlk/acore.sh" "$legion/compose.yaml" "$legion/scripts/compose.sh" "$legion/.env"
chmod +x "$wotlk/acore.sh"

cat > "$home/.config/server-management/config" <<EOF
allowed_dir=$wotlk
allowed_dir=$legion
server=wotlk|$wotlk
server=legion|$legion
EOF

cat > "$fake_bin/docker" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$DOCKER_TEST_LOG"
exit 0
EOF
chmod +x "$fake_bin/docker"

export HOME="$home"
export PATH="$fake_bin:$PATH"
export DOCKER_TEST_LOG="$docker_log"

list_output="$(bash "$ROOT/bin/server" list)"
grep -q 'wotlk.*azerothcore' <<< "$list_output"
grep -q 'legion.*legioncore' <<< "$list_output"

bash "$ROOT/bin/server" switch wotlk >/dev/null
grep -q 'compose up -d ac-authserver ac-worldserver' "$docker_log"
grep -q "dir=$wotlk" "$home/.wow-server-active"
grep -q 'type=azerothcore' "$home/.wow-server-active"

bash "$ROOT/bin/server" switch legion >/dev/null
grep -q 'compose down --remove-orphans' "$docker_log"
grep -q 'compose up -d mysql bnetserver worldserver' "$docker_log"
grep -q "dir=$legion" "$home/.wow-server-active"
grep -q 'type=legioncore' "$home/.wow-server-active"

echo "multi-server checks passed"
