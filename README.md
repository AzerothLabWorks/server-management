# server-management

Friendly command-line management for AzerothCore Docker servers.

The `server` command lets users run common server operations without remembering the longer Docker Compose commands:

```bash
server status
server logs
server restart
server stop
server start
server diagnose
server ip
```

## Install

Install the latest published version from GitHub:

```bash
curl -fsSL https://raw.githubusercontent.com/AzerothLabWorks/server-management/main/install/install.sh | bash
```

The installer downloads the `server` script from this repository and installs it as:

```text
~/.local/bin/server
```

If you already have a `server` command somewhere else, such as `~/bin/server`, the installer does not overwrite it. It installs the new copy to `~/.local/bin/server` and prints a note showing the existing command it found.

It also makes the command available from future terminal sessions. If `~/.local/bin` is not already on `PATH`, the installer adds this managed line to your shell profile, usually `~/.bashrc`, `~/.zshrc`, or `~/.profile`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

After installing, open a new terminal or source the profile file printed by the installer, then run:

```bash
server help
```

To install somewhere else:

```bash
curl -fsSL https://raw.githubusercontent.com/AzerothLabWorks/server-management/main/install/install.sh | SERVER_INSTALL_DIR=/usr/local/bin bash
```

To skip shell profile changes:

```bash
curl -fsSL https://raw.githubusercontent.com/AzerothLabWorks/server-management/main/install/install.sh | SERVER_UPDATE_PROFILE=0 bash
```

## Supported Environments

`server-management` is intended for machines that run an AzerothCore Docker server.

Supported:

- WSL2 on Windows, when Docker is installed and working
- Native Linux servers and desktops, such as Ubuntu, Debian, Fedora, Arch Linux, and similar distributions
- Steam Deck or SteamOS desktop mode, if Docker and Docker Compose are installed and working

Requirements:

- Bash
- Docker with `docker compose`
- An AzerothCore server directory containing `docker-compose.yml` and `acore.sh`

This tool manages the server, not the World of Warcraft game client. A Steam or Steam Deck install can still connect as a client, but `server-management` only controls the AzerothCore Docker services.

## Usage

Run commands from anywhere inside an AzerothCore server directory. A valid server directory contains both:

- `docker-compose.yml`
- `acore.sh`

Examples:

```bash
cd ~/wow-server-playerbots-hybrid
server start
server status
server logs
```

## Safety

`server-management` avoids blindly stopping the wrong server. When `server start` runs, it writes an active marker to:

```text
~/.wow-server-active
```

Most users should stop the server with:

```bash
server stop
```

If `server stop` or `server restart` refuses to run, read the message carefully. It usually means the tool thinks a different server directory is active. Change to the correct server folder and try again.

Advanced recovery option:

```bash
server --force stop
```

Use `server --force stop` only when you are sure you want to override the safety check. This is mainly useful if the active marker is missing, stale, or points to a server folder that no longer exists.

For stricter installs, add an allowlist:

```bash
mkdir -p ~/.config/server-management
cat > ~/.config/server-management/config <<'EOF'
allowed_dir=/home/ryan/wow-server-playerbots-hybrid
allowed_dir=/home/ryan/wow-server-playerbots-hybrid-dev
EOF
```

You can also use `SERVER_ALLOWED_DIRS` with colon-separated absolute paths.

## Diagnostics

Use:

```bash
server diagnose
```

The diagnostic report checks:

- Whether the current directory looks like an AzerothCore server
- Whether Docker is installed and responding
- Compose service status for database, authserver, and worldserver
- Likely realmlist IP address
- Common ports: `3724`, `8085`, and `7878`
- Recent authserver and worldserver logs

Use:

```bash
server ip
```

to print likely IP addresses and a realmlist example:

```text
set realmlist 192.168.1.25
```

## Commands

| Command | Description |
| --- | --- |
| `server start` | Start `ac-authserver` and `ac-worldserver`, letting Compose bring up dependencies |
| `server stop` | Stop the current active stack using Docker Compose |
| `server restart` | Stop, then start the current stack |
| `server status` | Show active marker, likely IP, and `ac-*` containers |
| `server logs` | Follow authserver and worldserver logs |
| `server diagnose` | Run troubleshooting checks |
| `server diagnostics` | Alias for `diagnose` |
| `server ip` | Show likely IP addresses for `realmlist.wtf` |
| `server config` | Show config and marker paths |

## Development

Run basic checks:

```bash
bash tests/smoke.sh
```

## Ideas For Future Improvements

- `server doctor --json` for support tickets or Discord troubleshooting
- `server backup` and `server restore` wrappers for database dumps
- `server console` to attach to worldserver
- `server update` to pull images/source and rebuild
- `server players` if SOAP or database access is configured
- `server realm set-ip` helper to update the auth database realmlist address
