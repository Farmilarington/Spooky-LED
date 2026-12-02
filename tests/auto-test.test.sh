#!/bin/sh
set -eu
cd "$(dirname "$0")/../experiments"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export SPOOKY_TEST_LED_ROOT="$tmp/led" SPOOKY_TEST_LOCK="$tmp/lock" SPOOKY_TEST_SLEEP="$tmp/delay"
setup() { for c in blue yellow; do d="$SPOOKY_TEST_LED_ROOT/$c:status"; mkdir -p "$d"; echo 1 > "$d/max_brightness"; echo "$1" > "$d/trigger"; echo 0 > "$d/brightness"; done; }
check() { for c in blue yellow; do [ "$(cat "$SPOOKY_TEST_LED_ROOT/$c:status/brightness")" = 0 ]; done; [ ! -e "$SPOOKY_TEST_LOCK" ]; }
run() { busybox ash auto-test.sh; }
printf '#!/bin/sh\nsleep "$1"\n' > "$SPOOKY_TEST_SLEEP"; chmod +x "$SPOOKY_TEST_SLEEP"
setup '[none] heartbeat timer pattern'
printf '%s\n' caps 'auto blue heartbeat' 'auto white wave' 'auto white wave' 'kernel white fast' 'sync orange slow' 'auto orange wave' off quit | run > "$tmp/log"; cat "$tmp/log"
grep -q 'OK: blue heartbeat (kernel)' "$tmp/log"; grep -q 'OK: white wave (sync)' "$tmp/log"; grep -q 'Unchanged: white wave (sync)' "$tmp/log"; grep -q 'Warning: independent' "$tmp/log"; grep -q 'OK: orange slow (sync)' "$tmp/log"; grep -q 'OK: orange wave (kernel)' "$tmp/log"; check
setup '[none]'; printf '%s\n' 'auto blue heartbeat' 'kernel orange fast' status quit | run > "$tmp/log"; cat "$tmp/log"; grep -q 'OK: blue heartbeat (sync)' "$tmp/log"; grep -q 'Unavailable: current effect unchanged' "$tmp/log"; grep -q 'Status: blue heartbeat (sync)' "$tmp/log"; check
rm "$SPOOKY_TEST_SLEEP"; setup '[none] heartbeat timer'; printf '%s\n' caps 'auto blue heartbeat' 'auto white fast' status 'kernel orange fast' quit | run > "$tmp/log"; cat "$tmp/log"; grep -q 'Sync: no' "$tmp/log"; grep -q 'Status: blue heartbeat (kernel)' "$tmp/log"; grep -q 'OK: orange fast (kernel)' "$tmp/log"; check
echo 'PASS auto selector mock checks'
