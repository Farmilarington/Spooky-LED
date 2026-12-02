#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pid=''
trap '[ -z "$pid" ] || { kill -TERM "$pid" 2>/dev/null || :; wait "$pid" || :; }; rm -rf "$tmp"' EXIT
export SPOOKY_TEST_LED_ROOT="$tmp/leds" SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_SLEEP="$tmp/delay" SNAPSHOTS="$tmp/snap"
for c in blue yellow red; do
    d="$SPOOKY_TEST_LED_ROOT/$c:status"
    mkdir -p "$d"; echo 1 > "$d/max_brightness"; echo none > "$d/trigger"; echo 0 > "$d/brightness"
done
cat > "$tmp/delay" <<'EOF'
#!/bin/sh
[ "$1" = 0.01 ] && exit 0
for c in blue yellow red; do
    tr -d '\n' < "$SPOOKY_TEST_LED_ROOT/$c:status/brightness" >> "$SNAPSHOTS"
done
echo >> "$SNAPSHOTS"
EOF
chmod +x "$tmp/delay"
run() { busybox ash experiments/palette-test.sh "$@"; }
run 3 palette 1
[ "$(tr '\n' ' ' < "$SNAPSHOTS")" = '100 000 010 000 001 000 110 000 101 000 011 000 111 000 ' ]
for c in blue yellow red; do [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/brightness")" = 0 ]; done
[ ! -e "$SPOOKY_TEST_LOCK" ]
: > "$SNAPSHOTS"
echo 1 > "$SPOOKY_TEST_LED_ROOT/red:status/brightness"
echo heartbeat > "$SPOOKY_TEST_LED_ROOT/red:status/trigger"
run 2 palette 1
[ "$(tr '\n' ' ' < "$SNAPSHOTS")" = '101 001 011 001 111 001 ' ]
[ "$(cat "$SPOOKY_TEST_LED_ROOT/red:status/brightness")" = 1 ]
[ "$(cat "$SPOOKY_TEST_LED_ROOT/red:status/trigger")" = heartbeat ]
if run 2 red 1; then exit 1; fi
if run 3 chase 11; then exit 1; fi
mv "$SPOOKY_TEST_LED_ROOT/red:status" "$tmp/red"
if run 3 palette 1; then exit 1; fi
# Two-channel mode must work without any red directory.
SPOOKY_TEST_SLEEP="$(command -v true)" run 2 chase 1
mv "$tmp/red" "$SPOOKY_TEST_LED_ROOT/red:status"
echo none > "$SPOOKY_TEST_LED_ROOT/red:status/trigger"
mkdir "$SPOOKY_TEST_LOCK"
if run 3 palette 1; then exit 1; fi
[ "$(cat "$SPOOKY_TEST_LED_ROOT/red:status/brightness")" = 1 ]
rmdir "$SPOOKY_TEST_LOCK"
export SPOOKY_TEST_SLEEP="$(command -v sleep)"
busybox ash experiments/palette-test.sh 3 rose 10 > "$tmp/log" 2>&1 & pid=$!
n=0
until grep -q 'mask=111' "$tmp/log"; do n=$((n+1)); [ "$n" -lt 100 ] || { cat "$tmp/log"; exit 1; }; sleep 0.05; done
kill -TERM "$pid"
rc=0; wait "$pid" || rc=$?; pid=''
[ "$rc" = 143 ]
for c in blue yellow red; do [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/brightness")" = 0 ]; done
[ ! -e "$SPOOKY_TEST_LOCK" ]
echo 'PASS palette mask, two-channel compatibility and cleanup checks'
