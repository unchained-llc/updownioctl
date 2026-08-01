#!/bin/sh

set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d "${TMPDIR:-/tmp}/updownio-test.XXXXXX")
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
if [ "$method" = "GET" ]; then
  cat > "$output" <<'JSON'
[
  {"token":"one1","url":"https://one.example","alias":"One","enabled":true},
  {"token":"two2","url":"https://two.example","alias":"","enabled":false},
  {"token":"three3","url":"https://three.example","alias":"Three","enabled":true}
]
JSON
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

output=$("$ROOT/bin/updownio" stop-all --yes)
printf '%s' "$output" | grep -F '3 monitors updated.' >/dev/null || fail "stop-all output"
[ "$(wc -l < "$MOCK_LOG" | tr -d ' ')" = "3" ] || fail "stop-all request count"
grep -F 'PUT https://mock.invalid/api/checks/one1 enabled=false' "$MOCK_LOG" >/dev/null || fail "one1 was not stopped"
grep -F 'PUT https://mock.invalid/api/checks/three3 enabled=false' "$MOCK_LOG" >/dev/null || fail "three3 was not stopped"

: > "$MOCK_LOG"
output=$("$ROOT/bin/updownio" resume-all --yes)
printf '%s' "$output" | grep -F '3 monitors updated.' >/dev/null || fail "resume-all output"
grep -F 'PUT https://mock.invalid/api/checks/one1 enabled=true' "$MOCK_LOG" >/dev/null || fail "one1 was not resumed"
grep -F 'PUT https://mock.invalid/api/checks/two2 enabled=true' "$MOCK_LOG" >/dev/null || fail "two2 was not resumed"
grep -F 'PUT https://mock.invalid/api/checks/three3 enabled=true' "$MOCK_LOG" >/dev/null || fail "three3 was not resumed"

"$ROOT/bin/updownio" --version | grep -F 'updownio 0.2.0' >/dev/null || fail "version"
"$ROOT/bin/updownio" --help | grep -F 'updownio stop-all' >/dev/null || fail "help"

printf 'OK\n'
