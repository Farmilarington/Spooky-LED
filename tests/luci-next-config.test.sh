#!/bin/sh
set -eu
set -f
cd "$(dirname "$0")/.."
. experiments/luci-next/root/usr/share/spooky-next/config-lib.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
conf=experiments/controller-test.conf
load_next "$conf"
validate_cross
for c in blue yellow red; do mkdir -p "$tmp/$c:status"; echo 1 > "$tmp/$c:status/max_brightness"; echo '[none] timer' > "$tmp/$c:status/trigger"; done
validate_hardware "$tmp"
RED_LED=red:status; ENGINE=auto; UPDATE_COLOR=rose
validate_cross && validate_hardware "$tmp"
write_next > "$tmp/conf"
load_next "$tmp/conf"; [ "$UPDATE_COLOR" = rose ]
[ "$(wc -l < "$tmp/conf")" -eq 58 ]
RED_LED=''; if validate_cross; then exit 1; fi
RED_LED=blue:status; if validate_cross; then exit 1; fi
RED_LED=red:status; UPDATE_EFFECT=alternate; if validate_cross; then exit 1; fi
UPDATE_EFFECT=slow; ENGINE=sync; NORMAL_EFFECT=netdev; if validate_cross; then exit 1; fi
NORMAL_EFFECT=heartbeat; echo 255 > "$tmp/red:status/max_brightness"; if validate_hardware "$tmp"; then exit 1; fi
if valid_value RED_LED '../../etc/passwd'; then exit 1; fi
if valid_value NORMAL_COLOR '$(touch /tmp/owned)'; then exit 1; fi
cp "$conf" "$tmp/bad"; echo "RED_LED='red:status'" >> "$tmp/bad"; if load_next "$tmp/bad"; then exit 1; fi
# Without a third channel, dimmable hardware is allowed in Kernel, not Sync.
load_next "$conf"
echo 255 > "$tmp/blue:status/max_brightness"
ENGINE=kernel
validate_cross && validate_hardware "$tmp"
ENGINE=sync
if validate_hardware "$tmp"; then exit 1; fi
echo 'PASS server literal schema, channel and compatibility checks'
