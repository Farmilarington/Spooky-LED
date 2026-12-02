#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pid=''
trap '[ -z "$pid" ] || { kill -TERM "$pid" 2>/dev/null || :; wait "$pid" || :; }; rm -rf "$tmp"' EXIT
export SPOOKY_CONF="$tmp/conf" SPOOKY_LED_ROOT="$tmp/leds"
export SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_EVENT="$tmp/event" SPOOKY_TEST_SLEEP="$(command -v sleep)" SPOOKY_TEST_POLLS=60
for c in blue yellow red; do
    d="$SPOOKY_LED_ROOT/$c:status"
    mkdir -p "$d"; echo 1 > "$d/max_brightness"; echo none > "$d/trigger"; echo 0 > "$d/brightness"
done
cp experiments/controller-test.conf "$SPOOKY_CONF"
sed -i "s/^RED_LED=.*/RED_LED=red:status/;s/^ENGINE=.*/ENGINE=auto/;s/^POLL_SECONDS=.*/POLL_SECONDS=1/;s/^NORMAL_COLOR=.*/NORMAL_COLOR=red/;s/^NORMAL_EFFECT=.*/NORMAL_EFFECT=steady/;s/^UPDATE_COLOR=.*/UPDATE_COLOR=rose/;s/^UPDATE_EFFECT=.*/UPDATE_EFFECT=slow/;s/^SLOW_ON_MS=.*/SLOW_ON_MS=1000/;s/^SLOW_OFF_MS=.*/SLOW_OFF_MS=200/;s/^SSH_COLOR=.*/SSH_COLOR=pink/;s/^SSH_EFFECT=.*/SSH_EFFECT=steady/;s/^DEVICE_COLOR=.*/DEVICE_COLOR=fire/;s/^DEVICE_EFFECT=.*/DEVICE_EFFECT=steady/" "$SPOOKY_CONF"
run() { busybox ash experiments/controller-test.sh "$@"; }
mask() { for c in blue yellow red; do tr -d '\n' < "$SPOOKY_LED_ROOT/$c:status/brightness"; done; }
await_log() {
    local n=0
    until grep -q "$1" "$tmp/log"; do n=$((n+1)); [ "$n" -lt 100 ] || { cat "$tmp/log"; return 1; }; sleep 0.05; done
}
await_mask() {
    local n=0
    until [ "$(mask)" = "$1" ]; do n=$((n+1)); [ "$n" -lt 100 ] || { cat "$tmp/log"; return 1; }; sleep 0.05; done
}
run check
run doctor > "$tmp/doctor"
grep -q 'UPDATE: rose / slow (sync)' "$tmp/doctor"
busybox ash experiments/controller-test.sh run > "$tmp/log" 2>&1 & pid=$!
await_log 'mode=normal'; await_mask 001
run event ssh 10; await_log 'mode=ssh'; await_mask 101
run event device 10; await_log 'mode=device'; await_mask 011
run event update 10; await_log 'backend=sync color=rose effect=slow'; await_mask 111
run clear-event; await_mask 001
kill -TERM "$pid"; wait "$pid"; pid=''
[ "$(mask)" = 000 ]; [ ! -e "$SPOOKY_TEST_LOCK" ]
sed -i 's/^RED_LED=.*/RED_LED=blue:status/' "$SPOOKY_CONF"
if run check; then exit 1; fi
sed -i "s/^RED_LED=.*/RED_LED=''/;s/^NORMAL_COLOR=.*/NORMAL_COLOR=blue/" "$SPOOKY_CONF"
# Red-dependent profile must be reported unavailable when disabled.
if run doctor; then exit 1; fi
echo 1 > "$SPOOKY_LED_ROOT/red:status/brightness"
SPOOKY_TEST_POLLS=1 run run
[ "$(mask)" = 001 ]
echo 'PASS optional red controller and legacy pair isolation'
