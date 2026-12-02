#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pid=''; trap '[ -z "$pid" ] || { kill -TERM "$pid" 2>/dev/null || :; wait "$pid" || :; }; rm -rf "$tmp"' EXIT
export SPOOKY_TEST_LED_ROOT="$tmp/leds" SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_SLEEP="$tmp/delay"
setup() { for c in blue yellow; do d="$SPOOKY_TEST_LED_ROOT/$c:status"; mkdir -p "$d"; echo 1 > "$d/max_brightness"; echo '[none] timer heartbeat' > "$d/trigger"; echo 0 > "$d/brightness"; done; }
check_off() { for c in blue yellow; do [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/brightness")" = 0 ]; [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/trigger")" = none ]; done; [ ! -e "$SPOOKY_TEST_LOCK" ]; }
setup
printf '#!/bin/sh\nsleep "$1"\n' > "$SPOOKY_TEST_SLEEP"; chmod +x "$SPOOKY_TEST_SLEEP"
{ echo 'blue heartbeat'; echo 'white wave'; sleep 0.15; echo status; echo 'white wave'; echo 'orange fast'; echo 'white breath'; sleep 0.15; echo 'white heartbeat'; echo 'white slow'; echo 'white fast'; sleep 0.15; echo 'bad; command'; echo off; echo status; echo quit; } | busybox ash experiments/interactive-test.sh > "$tmp/log"
cat "$tmp/log"
grep -q 'Unchanged: white wave' "$tmp/log"; grep -q 'Invalid command' "$tmp/log"; grep -q 'Status: off (off), worker=none' "$tmp/log"; check_off
setup
printf 'white slow\n' | busybox ash experiments/interactive-test.sh > "$tmp/log"; check_off
setup
mkfifo "$tmp/in"; exec 3<> "$tmp/in"
busybox ash experiments/interactive-test.sh < "$tmp/in" > "$tmp/log" & pid=$!
printf 'white slow\n' >&3
n=0; until grep -q 'OK: white slow' "$tmp/log"; do n=$((n+1)); [ "$n" -lt 100 ]; sleep 0.02; done
if printf quit | busybox ash experiments/interactive-test.sh; then exit 1; fi
kill -TERM "$pid"; rc=0; wait "$pid" || rc=$?; pid=''; [ "$rc" = 143 ]; check_off; sleep 1.1; check_off
printf 'PASS local interactive mock tests\n'
