#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
. experiments/spooky-next-test
BASE="$tmp"
LOCK="$tmp/lock"
PRODUCTION="$tmp/old"
printf '#!/bin/sh\n[ "$1" = check ]\n' > "$BASE/controller-test.sh"
printf '%s\n' MONITOR_MODE=standalone ENGINE=auto POLL_SECONDS=2 > "$BASE/controller-procd.conf"
opened=0; closed=0; active=0
service_running() { [ "$active" = 1 ]; }
procd_open_instance() { opened=$((opened+1)); }
procd_set_param() { printf '%s\n' "$*" >> "$tmp/params"; }
procd_close_instance() { closed=$((closed+1)); }
start_service
[ "$opened" = 1 ] && [ "$closed" = 1 ]
grep -Fxq "command /bin/sh $BASE/controller-test.sh run" "$tmp/params"
grep -Fxq "env SPOOKY_CONF=$BASE/controller-procd.conf SPOOKY_TEST_LOCK=$LOCK SPOOKY_TEST_EVENT=$BASE/procd.event SPOOKY_TEST_POLLS=120" "$tmp/params"
grep -Fxq 'term_timeout 10' "$tmp/params"
if grep -q '^respawn ' "$tmp/params"; then exit 1; fi
mkdir "$LOCK"
if start_service; then exit 1; fi
[ "$opened" = 1 ]
# Simulate delayed cleanup, then a stale lock: never remove the latter.
sleep() { rmdir "$LOCK"; }
service_stopped
[ ! -e "$LOCK" ]
mkdir "$LOCK"
sleep() { :; }
if service_stopped; then exit 1; fi
[ -d "$LOCK" ]
rmdir "$LOCK"
printf '#!/bin/sh\nexit 0\n' > "$PRODUCTION"; chmod +x "$PRODUCTION"
if start_service; then exit 1; fi
[ "$opened" = 1 ]
rm "$PRODUCTION"
printf '%s\n' MONITOR_MODE=zms ENGINE=auto POLL_SECONDS=2 > "$BASE/controller-procd.conf"
if start_service; then exit 1; fi
[ "$opened" = 1 ]
echo 'PASS procd wrapper mock checks'
