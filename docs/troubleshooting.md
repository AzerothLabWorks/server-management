# Troubleshooting

Start with:

```bash
server diagnose
```

## Client Cannot Connect

Check the IP shown by:

```bash
server ip
```

Then update the client `realmlist.wtf`:

```text
set realmlist YOUR_SERVER_IP
```

If the auth server works but world login fails, confirm port `8085` is open between the client and server.

## Docker Is Not Responding

If diagnostics reports that Docker is not responding:

```bash
docker info
```

Start Docker Desktop, Docker Engine, or the system service used by your host.

## Wrong Server Directory

Run commands from inside the intended AzerothCore directory:

```bash
cd ~/wow-server-playerbots-hybrid
server status
```

If stop or restart refuses because the active marker points elsewhere, change to that directory or use `--force` only when you are sure.

## Ports

Default AzerothCore ports:

| Port | Purpose |
| --- | --- |
| `3724` | Auth server |
| `8085` | World server |
| `7878` | SOAP |

Legion uses TCP `1119` for Battle.net authentication, `8081` for the local REST
login endpoint, and `8085`/`8086` for world traffic. Only one WoTLK or Legion
stack should own `8085` at a time; use `server switch` rather than starting both.
