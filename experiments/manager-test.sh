#!/bin/sh
# Finite handoff experiment; not an installed daemon.
set -f
fail() { echo "manager-test: $*" >&2; exit 1; }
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
worker=''; stopping=0; owned=0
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
        # A trapped signal can interrupt wait before the child exits.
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
# Child writes brightness only. Parent owns trigger changes and cleanup.
sync_worker() {
    trap - EXIT
    trap 'exit 143' TERM
    trap 'exit 130' INT
    trap 'exit 129' HUP
    seq="$1"
    rounds=0
    while [ "$rounds" -lt 120 ]; do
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
hold() {
    local n=$1
    while [ "$n" -gt 0 ]; do
        check_stop
        if [ -n "$worker" ]; then kill -0 "$worker" 2>/dev/null || fail 'worker exited early'; fi
        "$delay" 0.2 || fail 'delay failed'
        n=$((n-1))
    done
    check_stop
}
handoff() {
    check_stop
    stop_worker || fail 'worker did not stop cleanly'
    check_stop
    clear_leds || fail 'cannot reset LEDs'
    check_stop
    case "$1" in
        kernel-blue) printf 'heartbeat\n' > "$b/trigger" || fail 'heartbeat failed';;
        kernel-orange) printf 'timer\n' > "$y/trigger" && printf '200\n' > "$y/delay_on" && printf '200\n' > "$y/delay_off" || fail 'timer failed';;
        sync-wave) sequence='1 0.1 0 0.2 1 0.2 0 0.2 1 0.4 0 0.6'; sync_worker "$sequence" & worker=$!;;
        sync-heartbeat) sequence='1 0.12 0 0.18 1 0.12 0 1.1'; sync_worker "$sequence" & worker=$!;;
        off) :;;
        *) fail 'unknown stage';;
    esac
    printf 'Stage: %s\n' "$1"
    hold "$2"
}
handoff kernel-blue 15
handoff sync-wave 20
handoff kernel-orange 15
handoff sync-heartbeat 20
handoff off 5
printf 'PASS: all handoffs completed\n'
