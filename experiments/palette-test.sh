#!/bin/sh
# Finite multi-channel preview. Never install as a service.
set -f
fail() { echo "palette-test: $*" >&2; exit 1; }
[ "$#" = 3 ] || fail "usage: $0 2|3 palette|chase|heartbeat|COLOR REPEATS (1..10)"
channels=$1; effect=$2; repeats=$3
case "$channels" in 2|3) :;; *) fail "choose 2 or 3 channels";; esac
case "$repeats" in [1-9]|10) :;; *) fail "invalid repeats";; esac
case "$effect" in
    palette)
        steps='100 1 000 0.3 010 1 000 0.3 110 1 000 0.3'
        [ "$channels" = 2 ] || steps='100 1 000 0.3 010 1 000 0.3 001 1 000 0.3 110 1 000 0.3 101 1 000 0.3 011 1 000 0.3 111 1 000 0.3';;
    chase)
        steps='100 0.35 010 0.35 110 0.35 000 0.35'
        [ "$channels" = 2 ] || steps='100 0.35 010 0.35 001 0.35 110 0.35 101 0.35 011 0.35 111 0.35 000 0.35';;
    heartbeat)
        steps='110 0.12 000 0.18 110 0.12 000 1.1'
        [ "$channels" = 2 ] || steps='101 0.12 000 0.18 101 0.12 000 1.1';;
    blue) steps='100 2';;
    orange) steps='010 2';;
    white) steps='110 2';;
    red) steps='001 2';;
    pink) steps='101 2';;
    fire) steps='011 2';;
    rose) steps='111 2';;
    off) steps='000 2';;
    *) fail "unsupported effect or color";;
esac
# Validate all masks before acquiring ownership or changing any LED.
set -- $steps
while [ "$#" -gt 0 ]; do
    case "$1" in [01][01]0) :;; [01][01]1) [ "$channels" = 3 ] || fail "red channel required";; *) fail "invalid mask";; esac
    shift 2
done
root=${SPOOKY_TEST_LED_ROOT:-/sys/class/leds}
lock=${SPOOKY_TEST_LOCK:-/tmp/spooky-sync-test.lock}
delay=${SPOOKY_TEST_SLEEP:-/usr/libexec/sleep-coreutils}
b="$root/blue:status"; y="$root/yellow:status"; r="$root/red:status"
set -- "$b" "$y"
[ "$channels" = 2 ] || set -- "$@" "$r"
if [ "$root" = /sys/class/leds ]; then
    for service in /etc/init.d/spooky-led /tmp/spooky-next/spooky-next-test; do
        if [ -x "$service" ] && "$service" running >/dev/null 2>&1; then
            fail "stop $service first"
        fi
    done
fi
for d in "$@"; do
    [ "$(cat "$d/max_brightness" 2>/dev/null)" = 1 ] || fail "binary channel required: $d"
    [ -w "$d/brightness" ] && [ -w "$d/trigger" ] || fail "unwritable channel: $d"
    triggers=$(cat "$d/trigger") || fail "cannot read triggers"
    case " $triggers " in *" none "*|*" [none] "*) :;; *) fail "none trigger unavailable: $d";; esac
done
[ -x "$delay" ] && "$delay" 0.01 || fail "subsecond delay helper unavailable"
umask 077
mkdir "$lock" 2>/dev/null || fail "experiment already running or stale lock: $lock"
cleanup() {
    rc=$?
    trap - EXIT
    trap '' TERM INT HUP
    for d in "$b" "$y"; do
        echo none > "$d/trigger" || rc=1
        echo 0 > "$d/brightness" || rc=1
    done
    if [ "$channels" = 3 ]; then
        echo none > "$r/trigger" || rc=1
        echo 0 > "$r/brightness" || rc=1
    fi
    rmdir "$lock" || rc=1
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT
trap 'exit 129' HUP
for d in "$@"; do
    echo none > "$d/trigger" && echo 0 > "$d/brightness" || fail "initial reset failed: $d"
done
# One scheduler; sequential sysfs writes, not atomic PWM.
show_mask() {
    local mask="$1" bv yv rv
    bv=${mask%??}; rv=${mask#??}; yv=${mask#?}; yv=${yv%?}
    echo "$bv" > "$b/brightness" && echo "$yv" > "$y/brightness" || return 1
    if [ "$channels" = 3 ]; then echo "$rv" > "$r/brightness" || return 1; fi
    echo "mask=$mask" >&2
}
n=$repeats
while [ "$n" -gt 0 ]; do
    set -- $steps
    while [ "$#" -gt 0 ]; do
        show_mask "$1" && "$delay" "$2" || fail "write or delay failed"
        shift 2
    done
    n=$((n-1))
done
