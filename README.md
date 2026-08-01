# updownio-cli

A shell-based CLI to control [updown.io](https://updown.io/) monitors from your terminal.

## Features

- Stop all monitors
- Resume all monitors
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

# Stop selected monitors
updownio stop

# Stop/resume all monitors
updownio stop-all
updownio resume-all
updownio start-all   # alias of resume-all

# Bulk operations (run immediately)
updownio stop-all
updownio resume-all

# Optional compatibility flags (accepted)
updownio stop-all --yes
updownio resume-all --non-interactive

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
| `/` | Start incremental filter mode |
| `Enter` | Run stop on selected monitors (or exit filter mode) |
| `Backspace` | Delete a character in filter mode |
| `Esc` / `q` | Cancel (or exit filter mode) |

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
