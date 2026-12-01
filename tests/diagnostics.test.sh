#!/bin/sh
set -eu
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export SPOOKY_LED_ROOT="$TMP/leds"
export SPOOKY_CONF="$TMP/config"
cp spooky-led.conf "$SPOOKY_CONF"
printf '\nMONITOR_MODE=standalone\n' >> "$SPOOKY_CONF"
mkdir "$SPOOKY_LED_ROOT"
make_led() {
    mkdir "$SPOOKY_LED_ROOT/$1"
    printf '1\n' > "$SPOOKY_LED_ROOT/$1/max_brightness"
    printf '%s\n' "$2" > "$SPOOKY_LED_ROOT/$1/trigger"
    printf '0\n' > "$SPOOKY_LED_ROOT/$1/brightness"
}
make_led blue:status '[none] timer heartbeat pattern'
make_led yellow:status '[none] timer heartbeat pattern'
make_led mt76-phy0 '[none] phy0rx phy0tx'
ctl() { busybox ash spooky-led.sh "$@"; }
[ "$(ctl detect)" = "$(printf 'BLUE_LED=blue:status\nORANGE_LED=yellow:status')" ]
ctl leds | grep -q mt76-phy0
ctl doctor > "$TMP/report"
grep -q 'OK   NORMAL' "$TMP/report"
grep -q 'OK   TESTING' "$TMP/report"
printf '[none] timer heartbeat\n' > "$SPOOKY_LED_ROOT/yellow:status/trigger"
if ctl doctor > "$TMP/report"; then exit 1; fi
grep -q 'WARN TESTING' "$TMP/report"
# Optional trigger warnings must not prevent the controller from starting.
ctl check
printf '\nPOLL_SECONDS=0\n' >> "$SPOOKY_CONF"
if ctl check 2>/dev/null; then exit 1; fi
printf '\nPOLL_SECONDS=10\n' >> "$SPOOKY_CONF"
printf '[none] timer heartbeat pattern\n' > "$SPOOKY_LED_ROOT/yellow:status/trigger"
# Startup is independent of temporary ZMS availability.
printf '\nMONITOR_MODE=zms\n' >> "$SPOOKY_CONF"
ctl check
make_led blue:system '[none] timer heartbeat pattern'
if ctl detect 2>/dev/null; then exit 1; fi
[ "$(cat "$SPOOKY_LED_ROOT/blue:status/brightness")" = 0 ]
[ "$(cat "$SPOOKY_LED_ROOT/yellow:status/brightness")" = 0 ]
echo 'Read-only discovery and diagnostics tests passed'
