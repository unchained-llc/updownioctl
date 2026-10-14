[English](README.md) | [日本語](README_ja.md)

# updownioctl

A POSIX `sh` + `jq` CLI for controlling [updown.io](https://updown.io/) monitors.

## Features

- Stop all monitors: `stop-all`
- Start all monitors: `start-all`
- Select multiple monitors interactively: `stop` / `start`
- Bulk updates only modify monitors that actually need a state change
- Monitoring state command for Homebridge: `status` (prints a status message and exits `0` when all monitors are enabled, otherwise exits `1`)
- Error check command: `health` (`exit 1` if any enabled monitor is down/errored)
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

Default install path: `/usr/local/bin/updownioctl`

Custom prefix:

```sh
make install PREFIX="$HOME/.local"
```

Run without installing:

```sh
./bin/updownioctl
```

## Usage

```sh
# Open interactive menu
updownioctl

# Select monitors to stop/start (interactive)
updownioctl stop
updownioctl start

# Stop/start all monitors
updownioctl stop-all
updownioctl start-all

# Print monitoring state for Homebridge state_cmd
updownioctl status

# Health check (enabled monitors only)
updownioctl health

# Invert check exit status (error=0, ok=1)
updownioctl health --invert-exit

# Reconfigure API key
updownioctl config
```

Compatibility flags (accepted):

```sh
updownioctl stop-all --yes
updownioctl start-all --non-interactive
```

## Interactive keys

### Main menu

- Press `1`..`5` to execute immediately (no Enter needed)
- Press `0` to cancel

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

If no API key exists, `updownioctl` prompts on first run.

API key page:

- https://updown.io/settings/edit

Saved config path:

- macOS: `~/Library/Application Support/updownioctl/config`
- Linux: `~/.config/updownioctl/config` (or `XDG_CONFIG_HOME` if set)

Permissions:

- config directory: `0700`
- config file: `0600`

Temporary key without saving:

```sh
UPDOWN_API_KEY=your-api-key updownioctl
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
