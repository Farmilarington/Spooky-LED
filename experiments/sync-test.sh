#!/bin/sh
# Experimental finite two-channel animation. No daemon or controller integration.
set -f
fail() { echo "sync-test: $*" >&2; exit 1; }
[ "$#" -eq 2 ] || fail "usage: $0 wave|breath|heartbeat|slow|fast REPEATS (1..60)"
case "$2" in ''|0*|*[!0-9]*) fail "invalid repeats";; esac
[ "${#2}" -le 2 ] && [ "$2" -le 60 ] || fail "invalid repeats"
case "$1" in
    wave|breath) steps='1 0.1 0 0.2 1 0.2 0 0.2 1 0.4 0 0.2 1 0.2 0 0.2 1 0.1 0 0.6';;
    heartbeat) steps='1 0.12 0 0.18 1 0.12 0 1.1';;
    slow) steps='1 1 0 1';;
    fast) steps='1 0.2 0 0.2';;
    *) fail "unsupported effect";;
esac
root=${SPOOKY_TEST_LED_ROOT:-/sys/class/leds}
b="$root/blue:status"; y="$root/yellow:status"
lock=${SPOOKY_TEST_LOCK:-/tmp/spooky-sync-test.lock}
delay=${SPOOKY_TEST_SLEEP:-/usr/libexec/sleep-coreutils}
for d in "$b" "$y"; do
    [ "$(cat "$d/max_brightness" 2>/dev/null)" = 1 ] || fail "binary channel required: $d"
    [ -w "$d/brightness" ] && [ -w "$d/trigger" ] || fail "unwritable channel: $d"
    triggers=$(cat "$d/trigger") || fail "cannot read triggers"
    case " $triggers " in *" none "*|*" [none] "*) :;; *) fail "none trigger unavailable";; esac
done
[ -x "$delay" ] && "$delay" 0.01 || fail "subsecond delay helper unavailable"
mkdir "$lock" 2>/dev/null || fail "prototype already running or stale lock: $lock"
cleanup() {
    rc=$?
    trap - EXIT
    trap '' TERM INT HUP
    printf '0\n' > "$b/brightness" || rc=1
    printf '0\n' > "$y/brightness" || rc=1
    rmdir "$lock" || rc=1
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT
trap 'exit 129' HUP
printf 'none\n' > "$b/trigger" && printf 'none\n' > "$y/trigger" || fail "cannot disable triggers"
printf '0\n' > "$b/brightness" && printf '0\n' > "$y/brightness" || fail "cannot clear LEDs"
n=$2
while [ "$n" -gt 0 ]; do
    set -- $steps
    while [ "$#" -gt 0 ]; do
        printf '%s\n' "$1" > "$b/brightness" &&
        printf '%s\n' "$1" > "$y/brightness" &&
        "$delay" "$2" || fail "write or delay failed"
        shift 2
    done
    n=$((n-1))
done
