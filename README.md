[English](README.md) | [日本語](README_ja.md)

# updownio-cli

A POSIX `sh` + `jq` CLI for controlling [updown.io](https://updown.io/) monitors.

## Features

- Stop all monitors: `stop-all`
- Start all monitors: `start-all`
- Select multiple monitors interactively: `stop` / `start`
- Bulk updates only modify monitors that actually need a state change
- Error check command: `check` (`exit 1` if any enabled monitor is down/errored)
- First-run API key setup and secure local config storage
- Fast parallel updates (`UPDOWN_CONCURRENCY`)

## Requirements

- POSIX-compatible `sh`
- `curl`
- `jq`
- `awk`, `mktemp`, `stty`

## Install

```sh
make install
```

Default install path: `/usr/local/bin/updownio`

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
# Open interactive menu
updownio

# Select monitors to stop/start (interactive)
updownio stop
updownio start

# Stop/start all monitors
updownio stop-all
updownio start-all

# Health check (enabled monitors only)
updownio check

# Invert check exit status (error=0, ok=1)
updownio check --invert-exit

# Reconfigure API key
updownio config
```

Compatibility flags (accepted):

```sh
updownio stop-all --yes
updownio start-all --non-interactive
```

## Interactive keys

### Main menu

- Press `1`..`4` to execute immediately (no Enter needed)

### Selection screen

| Key | Action |
|---|---|
| `k` / `↑` / `Ctrl-P` | Move up |
| `j` / `↓` / `Ctrl-N` | Move down |
| `Space` | Toggle selection and move cursor to next item |
| `A` | Select all currently visible items |
| `/` | Enter filter input mode |
| `Enter` | Run action with selected items (or exit filter input mode) |
| `Backspace` | Delete one character in filter input mode |
| `Esc` | Clear active filter (does not close selector) |
| `q` | Cancel selector |

## Configuration

If no API key exists, `updownio` prompts on first run.

API key page:

- https://updown.io/settings/edit

Saved config path:

- macOS: `~/Library/Application Support/updownio/config`
- Linux: `~/.config/updownio/config` (or `XDG_CONFIG_HOME` if set)

Permissions:

- config directory: `0700`
- config file: `0600`

Temporary key without saving:

```sh
UPDOWN_API_KEY=your-api-key updownio
```

## Environment variables

- `UPDOWN_API_KEY`: override saved key
- `UPDOWN_CONFIG_DIR`: override config directory
- `UPDOWN_CONCURRENCY`: parallel workers for updates (default: `6`)
- `NO_COLOR=1`: disable ANSI color output

## Development

```sh
make lint
make test
```

## API usage

- `GET /api/checks`
- `PUT /api/checks/:token`

Authentication uses `X-API-KEY` header.

## License

MIT
