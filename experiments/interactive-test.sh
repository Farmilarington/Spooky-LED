#!/bin/sh
# Experimental foreground command manager. Run with BusyBox ash.
set -f
umask 077
fail() { echo "interactive-test: $*" >&2; exit 1; }
[ "$#" -eq 0 ] || fail 'no arguments expected'
root=${SPOOKY_TEST_LED_ROOT:-/sys/class/leds}
b="$root/blue:status"; y="$root/yellow:status"
lock=${SPOOKY_TEST_LOCK:-/tmp/spooky-sync-test.lock}
delay=${SPOOKY_TEST_SLEEP:-/usr/libexec/sleep-coreutils}
for d in "$b" "$y"; do
    [ "$(cat "$d/max_brightness" 2>/dev/null)" = 1 ] || fail 'binary channels required'
    [ -w "$d/brightness" ] && [ -w "$d/trigger" ] || fail 'unwritable channel'
    trigs=$(tr '[]' '  ' < "$d/trigger") || fail 'cannot read triggers'
    case " $trigs " in *' none '*) :;; *) fail 'none unavailable';; esac
    case "$d:$trigs" in "$b:"*'heartbeat'*) :;; "$y:"*'timer'*) :;; *) fail 'required kernel trigger missing';; esac
done
[ -x "$delay" ] && "$delay" 0.01 || fail 'subsecond delay unavailable'
worker=''; stopping=0; owned=0; current=off; backend=off
trap 'stopping=143' TERM
trap 'stopping=130' INT
trap 'stopping=129' HUP
clear_leds() {
    local rc=0 d
    for d in "$b" "$y"; do
        printf 'none\n' > "$d/trigger" || rc=1
        printf '0\n' > "$d/brightness" || rc=1
    done
    return "$rc"
}
stop_worker() {
    [ -n "$worker" ] || return 0
    local sent=0 rc=0
    kill -TERM "$worker" 2>/dev/null && sent=1
    while :; do
        wait "$worker"; rc=$?
        kill -0 "$worker" 2>/dev/null || break
    done
    worker=''
    [ "$sent" = 1 ] && [ "$rc" = 143 ]
}
cleanup() {
    rc=$?
    trap - EXIT
    trap '' TERM INT HUP
    if [ "$owned" = 1 ]; then
        stop_worker || rc=1
        clear_leds || rc=1
        rmdir "$lock" || rc=1
    fi
    exit "$rc"
}
trap cleanup EXIT
mkdir "$lock" 2>/dev/null || fail 'another experiment running or stale lock'
owned=1
check_stop() { [ "$stopping" = 0 ] || exit "$stopping"; }
# Only this direct child writes brightness while Sync is active.
sync_worker() {
    trap 'printf "0\n" > "$b/brightness"; printf "0\n" > "$y/brightness"' EXIT
    trap 'exit 143' TERM
    trap 'exit 130' INT
    trap 'exit 129' HUP
    seq="$1"
    rounds=0
    while [ "$rounds" -lt 600 ]; do
        set -- $seq
        while [ "$#" -gt 0 ]; do
            printf '%s\n' "$1" > "$b/brightness" &&
            printf '%s\n' "$1" > "$y/brightness" &&
            "$delay" "$2" || exit 1
            shift 2
        done
        rounds=$((rounds+1))
    done
    exit 1
}
check_worker() {
    [ -z "$worker" ] || kill -0 "$worker" 2>/dev/null || fail 'worker exited early'
}
handoff() {
    check_stop
    check_worker
    if [ "$current" = "$1" ]; then echo "Unchanged: $current"; return 0; fi
    stop_worker || fail 'worker did not stop cleanly'
    check_stop
    clear_leds || fail 'cannot reset LEDs'
    check_stop
    case "$1" in
        'blue heartbeat') backend=kernel; printf 'heartbeat\n' > "$b/trigger" || fail 'heartbeat failed';;
        'orange fast') backend=kernel; printf 'timer\n' > "$y/trigger" && printf '200\n' > "$y/delay_on" && printf '200\n' > "$y/delay_off" || fail 'timer failed';;
        'white wave'|'white breath') backend=sync; sync_worker '1 0.1 0 0.2 1 0.2 0 0.2 1 0.4 0 0.2 1 0.2 0 0.2 1 0.1 0 0.6' & worker=$!;;
        'white heartbeat') backend=sync; sync_worker '1 0.12 0 0.18 1 0.12 0 1.1' & worker=$!;;
        'white slow') backend=sync; sync_worker '1 1 0 1' & worker=$!;;
        'white fast') backend=sync; sync_worker '1 0.2 0 0.2' & worker=$!;;
        off) backend=off;;
        *) fail 'unknown stage';;
    esac
    current=$1
    printf 'OK: %s (%s)\n' "$current" "$backend"
}
clear_leds || fail 'cannot clear LEDs'
echo 'Ready. Type help. EOF or 60s without a command exits.'
while :; do
    check_stop
    check_worker
    printf 'spooky> '
    if ! IFS= read -r -t 60 line; then check_stop; echo 'Input closed or timed out'; break; fi
    check_stop
    check_worker
    case "$line" in
        'blue heartbeat'|'orange fast'|'white wave'|'white breath'|'white heartbeat'|'white slow'|'white fast'|off) handoff "$line";;
        status) printf 'Status: %s (%s), worker=%s\n' "$current" "$backend" "${worker:-none}";;
        help) echo 'blue heartbeat | orange fast | white wave | white breath | white heartbeat | white slow | white fast | off | status | quit';;
        quit) break;;
        *) echo 'Invalid command; type help';;
    esac
done
echo 'Closing manager'
