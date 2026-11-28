#!/bin/sh

set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d "${TMPDIR:-/tmp}/updownioctl-test.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/mockbin"

cat > "$TMP/mockbin/curl" <<'EOF'
#!/bin/sh
output=""
method="GET"
url=""
data=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --output) output=$2; shift 2 ;;
    --request) method=$2; shift 2 ;;
    --data-urlencode) data=$2; shift 2 ;;
    --write-out|--header) shift 2 ;;
    --silent|--show-error|--compressed) shift ;;
    *) url=$1; shift ;;
  esac
done
if [ "${MOCK_API_FAIL:-0}" = 1 ]; then exit 7; fi
if [ "$method" = PUT ] && [ "${MOCK_UPDATE_FAIL:-0}" = 1 ]; then
  printf '{"error":"update failed"}\n' > "$output"
  printf '500'
  exit 0
fi
if [ "$method" = "GET" ]; then
  if [ "${MOCK_CHECK_FAIL:-0}" = "1" ]; then
    cat > "$output" <<'JSON'
[
  {"token":"one1","url":"https://one.example","alias":"One","enabled":true,"down":true},
  {"token":"two2","url":"https://two.example","alias":"","enabled":false,"down":false},
  {"token":"three3","url":"https://three.example","alias":"Three","enabled":true,"down":false}
]
JSON
  else
    if [ "${MOCK_ALL_ENABLED:-0}" = "1" ]; then
      cat > "$output" <<'JSON'
[
  {"token":"one1","url":"https://one.example","alias":"One","enabled":true,"down":false},
  {"token":"two2","url":"https://two.example","alias":"","enabled":true,"down":false},
  {"token":"three3","url":"https://three.example","alias":"Three","enabled":true,"down":false}
]
JSON
    else
      cat > "$output" <<'JSON'
[
  {"token":"one1","url":"https://one.example","alias":"One","enabled":true,"down":false},
  {"token":"two2","url":"https://two.example","alias":"","enabled":false,"down":false},
  {"token":"three3","url":"https://three.example","alias":"Three","enabled":true,"down":false}
]
JSON
    fi
  fi
else
  printf '%s %s %s\n' "$method" "$url" "$data" >> "$MOCK_LOG"
  printf '{}\n' > "$output"
fi
printf '200'
EOF
chmod +x "$TMP/mockbin/curl"

export PATH="$TMP/mockbin:$PATH"
export MOCK_LOG="$TMP/requests.log"
export UPDOWN_API_KEY="test-key"
export UPDOWN_API_BASE="https://mock.invalid/api"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

# Keep CLI temporary files separate from fixtures, including a path with spaces.
export TMPDIR="$TMP/temp files"
mkdir -p "$TMPDIR"
assert_no_temp_files() {
  [ -z "$(ls -A "$TMPDIR")" ] || fail "CLI left temporary files behind"
}
for iteration in 1 2 3; do
  "$ROOT/bin/updownioctl" health >/dev/null || fail "repeated health"
  assert_no_temp_files
done

# Exercise the actual key decoder with file input instead of a terminal.
(
  awk '/^read_key\(\) \{/ { copying=1 } copying { print } copying && /^\}/ { exit }' \
    "$ROOT/bin/updownioctl" | sed 's@< /dev/tty@< "$TEST_KEY_FILE"@g' > "$TMP/read-key.sh"
  . "$TMP/read-key.sh"
  TEST_KEY_FILE="$TMP/key-input"
  for filter_mode in false true; do
    for input in k j q A; do
      printf '%s' "$input" > "$TEST_KEY_FILE"
      read_key || fail "read key $input"
      if [ "$filter_mode" = true ]; then
        [ "$KEY" = char ] && [ "$KEY_TEXT" = "$input" ] || fail "search must accept $input"
      else
        case "$input" in k) expected=up ;; j) expected=down ;; q) expected=quit ;; A) expected=all ;; esac
        [ "$KEY" = "$expected" ] || fail "normal shortcut $input"
      fi
    done
    for mapping in '020 up' '016 down' '177 backspace' '010 backspace' '012 enter' '040 space' '057 filter'; do
      code=${mapping% *}; expected=${mapping#* }
      printf '%b' "\\$code" > "$TEST_KEY_FILE"
      read_key || fail "read control key $code"
      [ "$KEY" = "$expected" ] || fail "control key $code in filter_mode=$filter_mode"
    done
  done
)

output=$("$ROOT/bin/updownioctl" stop-all --yes)
printf '%s' "$output" | grep -F '2 monitors updated.' >/dev/null || fail "stop-all output"
[ "$(wc -l < "$MOCK_LOG" | tr -d ' ')" = "2" ] || fail "stop-all request count"
grep -F 'PUT https://mock.invalid/api/checks/one1 enabled=false' "$MOCK_LOG" >/dev/null || fail "one1 was not stopped"
grep -F 'PUT https://mock.invalid/api/checks/three3 enabled=false' "$MOCK_LOG" >/dev/null || fail "three3 was not stopped"

: > "$MOCK_LOG"
output=$("$ROOT/bin/updownioctl" start-all --yes)
printf '%s' "$output" | grep -F '1 monitors updated.' >/dev/null || fail "start-all output"
[ "$(wc -l < "$MOCK_LOG" | tr -d ' ')" = "1" ] || fail "start-all request count"
grep -F 'PUT https://mock.invalid/api/checks/two2 enabled=true' "$MOCK_LOG" >/dev/null || fail "two2 was not started"
if grep -F 'PUT https://mock.invalid/api/checks/one1 enabled=true' "$MOCK_LOG" >/dev/null; then
  fail "already enabled one1 should not be updated"
fi
if grep -F 'PUT https://mock.invalid/api/checks/three3 enabled=true' "$MOCK_LOG" >/dev/null; then
  fail "already enabled three3 should not be updated"
fi

output=$("$ROOT/bin/updownioctl" status 2>&1) && fail "status should fail when a monitor is disabled"
printf '%s' "$output" | grep -F 'Not all monitors are enabled (2/3 enabled).' >/dev/null || fail "status disabled output"
MOCK_ALL_ENABLED=1 "$ROOT/bin/updownioctl" status >/dev/null || fail "status should succeed when all monitors are enabled"

output=$("$ROOT/bin/updownioctl" health)
printf '%s' "$output" | grep -F 'No monitor errors (2 checked).' >/dev/null || fail "health output"

if MOCK_CHECK_FAIL=1 "$ROOT/bin/updownioctl" health >/dev/null 2>&1; then
  fail "health should fail when monitor is down"
fi

if "$ROOT/bin/updownioctl" health --invert-exit >/dev/null 2>&1; then
  fail "health --invert-exit should fail when all monitors are healthy"
fi

if ! MOCK_CHECK_FAIL=1 "$ROOT/bin/updownioctl" health --invert-exit >/dev/null 2>&1; then
  fail "health --invert-exit should succeed when monitor is down"
fi

if MOCK_API_FAIL=1 "$ROOT/bin/updownioctl" health >/dev/null 2>&1; then
  fail "API connection failure must fail the command"
fi
assert_no_temp_files
if MOCK_UPDATE_FAIL=1 "$ROOT/bin/updownioctl" stop-all --yes >/dev/null 2>&1; then
  fail "parallel update failure must fail the command"
fi
assert_no_temp_files

# Signals must preserve the exit code and wait for workers before cleanup.
sed '$d' "$ROOT/bin/updownioctl" > "$TMP/functions.sh"
export TEST_FUNCTIONS="$TMP/functions.sh" TEST_WORKER_DONE="$TMP/worker-done"
cat > "$TMP/interrupted.sh" <<'EOF'
#!/bin/sh
. "$TEST_FUNCTIONS"
load_api_key || exit 1
initialize_temp_dir || exit 1
result_dir=$(new_temp) || exit 1
rm -f "$result_dir"
mkdir "$result_dir" || exit 1
(
  trap - 0 HUP INT TERM
  sleep 1
  api_request GET /checks > "$result_dir/response" && : > "$TEST_WORKER_DONE"
) &
kill -s "$TEST_SIGNAL" "$$"
exit 99
EOF
for signal_case in 'HUP 129' 'INT 130' 'TERM 143'; do
  export TEST_SIGNAL=${signal_case% *}
  expected_rc=${signal_case#* }
  rm -f "$TEST_WORKER_DONE"
  command_rc=0
  sh "$TMP/interrupted.sh" >/dev/null 2>&1 || command_rc=$?
  [ "$command_rc" = "$expected_rc" ] || fail "$TEST_SIGNAL exit code"
  [ -f "$TEST_WORKER_DONE" ] || fail "$TEST_SIGNAL removed a running worker's directory"
  assert_no_temp_files
done

"$ROOT/bin/updownioctl" --version | grep -F 'updownioctl 0.2.0' >/dev/null || fail "version"
"$ROOT/bin/updownioctl" --help | grep -F 'updownioctl start-all' >/dev/null || fail "help start-all"
"$ROOT/bin/updownioctl" --help | grep -F 'updownioctl status' >/dev/null || fail "help status"
if "$ROOT/bin/updownioctl" resume-all >/dev/null 2>&1; then
  fail "resume-all should be removed"
fi
"$ROOT/bin/updownioctl" --help | grep -F -- '--invert-exit' >/dev/null || fail "help invert-exit"

# Concurrent invocations must remove only their own directory.
printf 'keep\n' > "$TMPDIR/unrelated"
"$ROOT/bin/updownioctl" health >/dev/null &
first_pid=$!
"$ROOT/bin/updownioctl" health >/dev/null &
second_pid=$!
wait "$first_pid" || fail "first concurrent health"
wait "$second_pid" || fail "second concurrent health"
[ "$(cat "$TMPDIR/unrelated")" = keep ] || fail "removed unrelated temporary file"
rm "$TMPDIR/unrelated"
assert_no_temp_files
if TMPDIR="$TMP/missing" "$ROOT/bin/updownioctl" health >/dev/null 2>&1; then
  fail "temporary directory creation failure must fail the command"
fi
assert_no_temp_files
printf 'OK\n'
