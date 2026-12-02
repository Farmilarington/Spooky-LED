#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export SPOOKY_TEST_LED_ROOT="$tmp/leds" SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_SLEEP="$tmp/delay"
for c in blue yellow; do
    d="$SPOOKY_TEST_LED_ROOT/$c:status"
    mkdir -p "$d"
    echo 1 > "$d/max_brightness"
    echo '[none] timer pattern' > "$d/trigger"
    echo 1 > "$d/brightness"
done
printf '#!/bin/sh\nexit 0\n' > "$SPOOKY_TEST_SLEEP"
chmod +x "$SPOOKY_TEST_SLEEP"
run() { sh experiments/sync-test.sh "$@"; }
off() {
    for c in blue yellow; do
        [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/brightness")" = 0 ]
    done
    [ ! -e "$SPOOKY_TEST_LOCK" ]
}
run wave 1
off
run heartbeat 2
off
if run wave 0; then exit 1; fi
if run wave 61; then exit 1; fi
if run bogus 1; then exit 1; fi
printf '#!/bin/sh\n[ "$1" = 0.01 ]\n' > "$SPOOKY_TEST_SLEEP"
if run wave 1; then exit 1; fi
off
rm "$SPOOKY_TEST_SLEEP"
if run wave 1; then exit 1; fi
off
echo "sync prototype mock checks passed"
