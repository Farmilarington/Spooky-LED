#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pid=''
trap '[ -z "$pid" ] || { kill -TERM "$pid" 2>/dev/null || :; wait "$pid" || :; }; rm -rf "$tmp"' EXIT
export SPOOKY_CONF="$tmp/conf" SPOOKY_LED_ROOT="$tmp/leds"
export SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_EVENT="$tmp/event" SPOOKY_TEST_SLEEP="$(command -v sleep)" SPOOKY_TEST_POLLS=12
for c in blue yellow; do
    d="$SPOOKY_LED_ROOT/$c:status"
    mkdir -p "$d"; echo 1 > "$d/max_brightness"; echo none > "$d/trigger"; echo 0 > "$d/brightness"
done
cp experiments/controller-test.conf "$SPOOKY_CONF"
sed -i 's/^ENGINE=.*/ENGINE=auto/;s/^POLL_SECONDS=.*/POLL_SECONDS=1/;s/^SSH_COLOR=.*/SSH_COLOR=white/;s/^SSH_EFFECT=.*/SSH_EFFECT=wave/' "$SPOOKY_CONF"
# Simulate the observed builtin printf failure for old LED write formats.
# Other formatting (diagnostics, trigger parsing, duration conversion) is unchanged.
cat >> "$SPOOKY_CONF" <<'EOF'
printf() {
    case "$1" in
        'none\n'|'0\n'|'heartbeat\n'|'timer\n'|'pattern\n'|'1\n') return 1;;
        '%s\n') case "$2" in 0|1) return 1;; esac;;
    esac
    command printf "$@"
}
EOF
run() { busybox ash experiments/controller-test.sh "$@"; }
grep -Fxq "$(printf 'OWNER=%s%s' '$' '$')" experiments/controller-test.sh || { echo 'Invalid owner assignment'; exit 1; }
run check
run doctor > "$tmp/doctor"
grep -q 'NORMAL: blue / heartbeat (sync)' "$tmp/doctor"
busybox ash experiments/controller-test.sh run > "$tmp/log" 2>&1 & pid=$!
await_log() {
    local n=0
    until grep -q "$1" "$tmp/log"; do n=$((n+1)); [ "$n" -lt 100 ] || { cat "$tmp/log"; return 1; }; sleep 0.05; done
}
await_log 'mode=normal'
if run run; then echo 'second owner accepted'; exit 1; fi
run event ssh 3
await_log 'backend=sync color=white effect=wave'
run clear-event
n=0; until [ "$(grep -c 'mode=normal' "$tmp/log")" -ge 2 ]; do n=$((n+1)); [ "$n" -lt 100 ]; sleep 0.05; done
kill -TERM "$pid"; wait "$pid"; pid=''
for c in blue yellow; do [ "$(cat "$SPOOKY_LED_ROOT/$c:status/brightness")" = 0 ]; done
[ ! -e "$SPOOKY_TEST_LOCK" ]
sleep 0.6
for c in blue yellow; do [ "$(cat "$SPOOKY_LED_ROOT/$c:status/brightness")" = 0 ]; done
SPOOKY_TEST_SLEEP="$tmp/missing" run check
if SPOOKY_TEST_SLEEP="$tmp/missing" run doctor; then exit 1; fi
sed -i 's/^ENGINE=.*/ENGINE=sync/' "$SPOOKY_CONF"
if SPOOKY_TEST_SLEEP="$tmp/missing" run check; then exit 1; fi
echo 'PASS candidate monitor/event/worker tests'
