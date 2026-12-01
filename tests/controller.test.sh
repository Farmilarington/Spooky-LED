#!/bin/sh
# Fake sysfs: never touch physical LEDs.
set -eu
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export SPOOKY_LED_ROOT="$TMP/leds"
export SPOOKY_CONF="$TMP/config"
cp spooky-led.conf "$SPOOKY_CONF"
printf '\nMONITOR_MODE=standalone\n' >> "$SPOOKY_CONF"
for led in blue:status yellow:status; do
    mkdir -p "$SPOOKY_LED_ROOT/$led"
    printf '1\n' > "$SPOOKY_LED_ROOT/$led/max_brightness"
    for f in brightness trigger pattern repeat delay_on delay_off; do
        : > "$SPOOKY_LED_ROOT/$led/$f"
    done
done
B="$SPOOKY_LED_ROOT/blue:status"
Y="$SPOOKY_LED_ROOT/yellow:status"
ctl() { busybox ash spooky-led.sh "$@"; }
[ "$(ctl state)" = normal ]
ctl show blue steady
[ "$(cat "$B/brightness")" = 1 ]
[ "$(cat "$Y/brightness")" = 0 ]
ctl show white steady
[ "$(cat "$B/brightness")" = 1 ]
[ "$(cat "$Y/brightness")" = 1 ]
ctl show orange fast
[ "$(cat "$Y/trigger")" = timer ]
[ "$(cat "$Y/delay_on")" = 200 ]
[ "$(cat "$Y/delay_off")" = 200 ]
ctl show white breath
[ "$(cat "$B/trigger")" = pattern ]
[ "$(cat "$B/pattern")" = "$(cat "$Y/pattern")" ]
ctl show blue heartbeat
[ "$(cat "$B/trigger")" = heartbeat ]
ctl show off off
[ "$(cat "$B/brightness")" = 0 ]
[ "$(cat "$Y/brightness")" = 0 ]
ctl show blue steady
if ctl show blue invalid; then exit 1; fi
[ "$(cat "$B/brightness")" = 1 ]
if ctl show invalid alternate; then exit 1; fi
[ "$(cat "$B/brightness")" = 1 ]
if ctl event ssh 08; then exit 1; fi
printf 'Controller mock tests passed\n'
