#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pid=''
trap '[ -z "$pid" ] || { kill -TERM "$pid" 2>/dev/null || :; wait "$pid" || :; }; rm -rf "$tmp"' EXIT
export SPOOKY_TEST_LED_ROOT="$tmp/leds" SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_SLEEP="$tmp/delay"
setup() {
    for c in blue yellow; do
        d="$SPOOKY_TEST_LED_ROOT/$c:status"
        mkdir -p "$d"
        echo 1 > "$d/max_brightness"
        echo '[none] timer heartbeat' > "$d/trigger"
        echo 0 > "$d/brightness"
    done
}
check_off() {
    for c in blue yellow; do
        [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/brightness")" = 0 ]
        [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/trigger")" = none ]
    done
    [ ! -e "$SPOOKY_TEST_LOCK" ]
}
run() { "${TEST_SHELL:-sh}" experiments/manager-test.sh; }
setup
printf '#!/bin/sh\nsleep 0.02\n' > "$SPOOKY_TEST_SLEEP"
chmod +x "$SPOOKY_TEST_SLEEP"
mkdir "$SPOOKY_TEST_LOCK"
if run; then exit 1; fi
[ -d "$SPOOKY_TEST_LOCK" ]
[ "$(cat "$SPOOKY_TEST_LED_ROOT/blue:status/trigger")" = "[none] timer heartbeat" ]
rmdir "$SPOOKY_TEST_LOCK"
run > "$tmp/log"
grep -q 'PASS: all handoffs completed' "$tmp/log"
[ "$(grep -c '^Stage:' "$tmp/log")" = 5 ]
check_off
setup
"${TEST_SHELL:-sh}" experiments/manager-test.sh > "$tmp/log" & pid=$!
n=0
until grep -q '^Stage: sync-wave' "$tmp/log"; do
    n=$((n+1)); [ "$n" -lt 100 ]; sleep 0.02
 done
if run; then exit 1; fi
kill -TERM "$pid"
rc=0; wait "$pid" || rc=$?; pid=''
[ "$rc" = 143 ]
check_off
sleep 0.1
check_off
setup
printf '#!/bin/sh\n[ "$1" = 0.01 ]\n' > "$SPOOKY_TEST_SLEEP"
if run; then exit 1; fi
check_off
setup
printf '#!/bin/sh\n[ "$1" != 0.1 ] || exit 1\nsleep 0.02\n' > "$SPOOKY_TEST_SLEEP"
if run; then exit 1; fi
check_off
setup
rm "$SPOOKY_TEST_SLEEP"
if run; then exit 1; fi
[ ! -e "$SPOOKY_TEST_LOCK" ]
echo 'manager mock checks passed'
