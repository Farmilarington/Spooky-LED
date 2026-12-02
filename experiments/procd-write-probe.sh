#!/bin/sh
# Diagnostic only: compare LED writes under SSH and procd.
umask 077
lock=/tmp/spooky-sync-test.lock
if [ -x /etc/init.d/spooky-led ] && /etc/init.d/spooky-led running >/dev/null 2>&1; then
    echo 'Stop the installed LED service before probing' >&2
    exit 1
fi
mkdir "$lock" || exit 1
trap 'rmdir "$lock"' EXIT
trap 'exit 1' TERM INT HUP
echo '=== process ==='
id
grep -E '^(Uid|Gid|CapEff|NoNewPrivs|Seccomp):' /proc/$$/status
echo "PATH=$PATH"
mount | grep ' on /sys '
type printf
for c in blue yellow; do
    d="/sys/class/leds/$c:status"
    [ -r "$d/max_brightness" ] && [ "$(cat "$d/max_brightness")" = 1 ] || exit 1
done
for c in blue yellow; do
    d="/sys/class/leds/$c:status"
    echo "=== $c ==="
    ls -l "$d/trigger" "$d/brightness"
    test -w "$d/trigger"; echo "writable=$?"
    printf 'none\n' > "$d/trigger"; echo "builtin_printf=$?"
    echo none > "$d/trigger"; echo "builtin_echo=$?"
    /bin/busybox printf 'none\n' > "$d/trigger"; echo "external_printf=$?"
    echo 0 > "$d/brightness"; echo "brightness_echo=$?"
    echo "trigger=$(cat "$d/trigger")"
    echo "brightness=$(cat "$d/brightness")"
done
echo '=== probe completed (inspect individual codes) ==='
