# updownio-cli

A shell-based CLI to control [updown.io](https://updown.io/) monitors from your terminal.

## Features

- Stop all monitors
- Start all monitors
- Bulk actions update only monitors that actually need a state change
- Exit status check (`check`): exit 1 if any monitor is in error
- Select and stop multiple monitors in an interactive list
- First-run API key setup
- Environment override with `UPDOWN_API_KEY`
- Parallel bulk updates for faster execution

## Requirements

- POSIX-compatible `sh`
- `curl`
- `jq`

No Python, Go, or Node.js runtime is required.

Install `jq` on macOS if needed:

```sh
brew install jq
```

## Install

```sh
make install
```

By default it installs to `/usr/local/bin/updownio`.

Custom prefix:

```sh
make install PREFIX="$HOME/.local"
```

Run without installing:

```sh
./bin/updownio
```

## Usage

```sh
# Interactive action menu
updownio

# Stop/start selected monitors
updownio stop
updownio start

# Stop/start all monitors
updownio stop-all
updownio start-all
updownio check       # exit 1 if any monitor has errors
updownio check --invert-exit  # reverse exit code (error=0, ok=1)

# Bulk operations (run immediately)
updownio stop-all
updownio start-all

# Optional compatibility flags (accepted)
updownio stop-all --yes
updownio start-all --non-interactive

# Reconfigure API key
updownio config
```

## Interactive keys

### Main menu

- Press `1`, `2`, `3`, or `4` to switch immediately (no Enter needed)

### Selection screen

| Key | Action |
|---|---|
| `k` / `↑` / `Ctrl-P` | Move up |
| `j` / `↓` / `Ctrl-N` | Move down |
| `Space` | Toggle selection |
| `A` | Select all currently visible items |
| `/` | Start incremental filter mode |
| `Enter` | Run stop on selected monitors (or exit filter mode) |
| `Backspace` | Delete a character in filter mode |
| `Esc` | Clear active filter (does not cancel selection screen) |
| `q` | Cancel selection screen |

## First-run setup

If no API key is found, the CLI prompts for one. Use a **read-write API key** from:

- https://updown.io/settings/edit

Saved locations:

- macOS: `~/Library/Application Support/updownio/config`
- Linux: `~/.config/updownio/config` (or `XDG_CONFIG_HOME` if set)

Permissions are set to `0700` for the directory and `0600` for the file.

Temporary key without saving:

```sh
UPDOWN_API_KEY=your-api-key updownio
```

## Environment variables

- `UPDOWN_API_KEY`: override saved key
- `UPDOWN_CONFIG_DIR`: override config directory
- `UPDOWN_CONCURRENCY`: worker count for parallel bulk updates (default: `6`)
- `NO_COLOR=1`: disable ANSI colors

## Development

```sh
make lint
make test
```

## API usage

Uses `GET /api/checks` and `PUT /api/checks/:token` with the `X-API-KEY` header. JSON parsing is handled by `jq`.

## License

MIT
