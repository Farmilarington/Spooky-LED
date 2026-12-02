#!/bin/sh
# Experimental two-channel selector. BusyBox ash; foreground only.
set -f
umask 077
fail() { echo "auto-test: $*" >&2; exit 1; }
[ "$#" = 0 ] || fail 'no arguments expected'
root=${SPOOKY_TEST_LED_ROOT:-/sys/class/leds}
b="$root/blue:status"; y="$root/yellow:status"
lock=${SPOOKY_TEST_LOCK:-/tmp/spooky-sync-test.lock}
delay=${SPOOKY_TEST_SLEEP:-/usr/libexec/sleep-coreutils}
for d in "$b" "$y"; do
    [ "$(cat "$d/max_brightness" 2>/dev/null)" = 1 ] || fail 'binary channels required'
    [ -w "$d/brightness" ] && [ -w "$d/trigger" ] || fail 'unwritable channel'
done
bc=$(tr '[]' '  ' < "$b/trigger") || fail 'blue trigger read'
yc=$(tr '[]' '  ' < "$y/trigger") || fail 'yellow trigger read'
has() { case " $1 " in *" $2 "*) return 0;; *) return 1;; esac; }
has "$bc" none && has "$yc" none || fail 'none required'
soft=no
if [ -x "$delay" ] && "$delay" 0.01; then soft=yes; fi
worker=''; owned=0; stopping=0; current=off; backend=off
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
    rm -f "$lock/ready"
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
check_worker() { [ -z "$worker" ] || kill -0 "$worker" 2>/dev/null || fail 'worker exited early'; }
# Plan before changing the current effect. All sequences are built-in.
plan() {
    chosen=''; required=''; steps=''; on=0; off=0
    case "$3" in
        heartbeat) required=heartbeat; steps='1 120 0 180 1 120 0 1100';;
        fast) required=timer; on=200; off=200; steps='1 200 0 200';;
        slow) required=timer; on=1000; off=1000; steps='1 1000 0 1000';;
        wave|breath) required=pattern; steps='1 100 0 200 1 200 0 200 1 400 0 200 1 200 0 200 1 100 0 600';;
        *) return 1;;
    esac
    k=yes
    case "$2" in
        blue) has "$bc" "$required" || k=no;;
        orange) has "$yc" "$required" || k=no;;
        white) has "$bc" "$required" && has "$yc" "$required" || k=no;;
        *) return 1;;
    esac
    case "$1" in
        auto) if [ "$2" = white ]; then [ "$soft" = yes ] && chosen=sync; elif [ "$k" = yes ]; then chosen=kernel; elif [ "$soft" = yes ]; then chosen=sync; fi;;
        kernel) [ "$k" = yes ] && chosen=kernel;;
        sync) [ "$soft" = yes ] && chosen=sync;;
        *) return 1;;
    esac
    [ -n "$chosen" ]
}
# Durations converted to decimal seconds using integer arithmetic only.
worker_loop() {
    trap 'printf "0\n" > "$b/brightness"; printf "0\n" > "$y/brightness"' EXIT
    trap 'exit 143' TERM
    trap 'exit 130' INT
    trap 'exit 129' HUP
    local color=$1 seq=$2 n=0 v ms bv yv duration
    check_stop
    : > "$lock/ready" || exit 1
    while [ "$n" -lt 600 ]; do
        set -- $seq
        while [ "$#" -gt 0 ]; do
            v=$1; ms=$2; bv=0; yv=0
            case "$color" in blue) bv=$v;; orange) yv=$v;; white) bv=$v; yv=$v;; esac
            duration=$(printf '%d.%03d' "$((ms/1000))" "$((ms%1000))")
            printf '%s\n' "$bv" > "$b/brightness" &&
            printf '%s\n' "$yv" > "$y/brightness" &&
            "$delay" "$duration" || exit 1
            shift 2
        done
        n=$((n+1))
    done
    exit 1
}
start_worker() {
    local n=0
    worker_loop "$1" "$2" & worker=$!
    while [ ! -f "$lock/ready" ]; do
        check_worker
        n=$((n+1)); [ "$n" -lt 100 ] || fail 'worker startup timeout'
        "$delay" 0.01 || fail 'startup delay failed'
    done
    check_stop
}
kernel_one() {
    local d=$1 p='' v ms
    printf '%s\n' "$required" > "$d/trigger" || return 1
    case "$required" in
        timer) printf '%s\n' "$on" > "$d/delay_on" && printf '%s\n' "$off" > "$d/delay_off";;
        pattern) set -- $steps; while [ "$#" -gt 0 ]; do v=$1; ms=$2; p="$p $v $ms $v 0"; shift 2; done
            printf '%s\n' -1 > "$d/repeat" && printf '%s\n' "${p# }" > "$d/pattern";;
        heartbeat) return 0;;
    esac
}
apply() {
    check_stop; check_worker
    if ! plan "$1" "$2" "$3"; then echo 'Unavailable: current effect unchanged'; return 0; fi
    key="$2 $3"
    if [ "$key" = "$current" ] && [ "$backend" = "$chosen" ]; then echo "Unchanged: $key ($chosen)"; return 0; fi
    stop_worker || fail 'worker did not stop cleanly'
    check_stop; clear_leds || fail 'reset failed'; check_stop
    if [ "$chosen" = sync ]; then start_worker "$2" "$steps"; else
        case "$2" in
            blue) kernel_one "$b" || fail 'kernel write failed';;
            orange) kernel_one "$y" || fail 'kernel write failed';;
            white) echo 'Warning: independent kernel channels may drift'; kernel_one "$b" && kernel_one "$y" || fail 'kernel write failed';;
        esac
    fi
    current=$key; backend=$chosen
    echo "OK: $current ($backend)"
}
clear_leds || fail 'reset failed'
echo 'Ready. Type help. EOF or 60s idle exits.'
while :; do
    check_stop; check_worker
    printf 'spooky-auto> '
    if ! IFS= read -r -t 60 line; then check_stop; echo 'Input closed or timed out'; break; fi
    check_stop; check_worker
    case "$line" in
        help) echo 'auto|kernel|sync blue|orange|white heartbeat|fast|slow|wave|breath; caps; status; off; quit';;
        caps) printf 'Blue: %s\nYellow: %s\nSync: %s\n' "$bc" "$yc" "$soft";;
        status) printf 'Status: %s (%s), worker=%s\n' "$current" "$backend" "${worker:-none}";;
        off) stop_worker || fail 'worker did not stop cleanly'; clear_leds || fail 'reset failed'; current=off; backend=off; echo 'OK: off';;
        quit) break;;
        *) set -- $line; if [ "$#" = 3 ]; then apply "$@"; else echo 'Invalid command; type help'; fi;;
    esac
done
