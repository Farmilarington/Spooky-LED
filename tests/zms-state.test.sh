#!/bin/sh
set -eu
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export SPOOKY_CONF="$PWD/spooky-led.conf"
sed '/^case "${1:-run}" in/,$d' spooky-led.sh > "$TMP/functions"
. "$TMP/functions"
# Simulate the documented ubus fields. No live network, no LED writes.
health=1; steer_fail=false; up=true; failed=false; testing=false
call() {
    case "$1" in
        health) [ "$health" != timeout ] && printf 'health';;
        steer_status) printf 'vpn';;
        status) [ "$testing" != timeout ] && printf 'status';;
    esac
}
field() {
    case "$1:$2" in
        health:@.dots.steer) printf '%s' "$health";;
        health:@.steer_fail) printf '%s' "$steer_fail";;
        vpn:@.main_vpn.state.up) printf '%s' "$up";;
        vpn:@.main_vpn.state.failed) printf '%s' "$failed";;
        status:@.testing) printf '%s' "$testing";;
        status:@.strategy) printf '%s' 'mock';;
        *) return 1;;
    esac
}
expect() { read_state; [ "$MODE" = "$1" ]; }
expect normal
testing=true; expect testing
up=false; expect error
PRIORITY=testing; expect testing
testing=false; expect error
up=true; steer_fail=true; expect error
steer_fail=''; expect normal
testing=timeout
if read_state; then exit 1; fi
health=timeout
if read_state; then exit 1; fi
MONITOR_MODE=standalone; expect normal
echo 'ZMS state and priority regression tests passed'
