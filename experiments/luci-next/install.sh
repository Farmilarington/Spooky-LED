#!/bin/sh
set -eu
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo 'Run as root.' >&2; exit 1; }
[ -f /www/luci-static/resources/luci.js ] && [ -r /usr/share/libubox/jshn.sh ] && [ -x /etc/init.d/rpcd ] || { echo 'Modern LuCI and rpcd required.' >&2; exit 1; }
files='usr/share/spooky-next/config-lib.sh usr/share/spooky-next/default.conf usr/libexec/rpcd/spooky-next usr/share/rpcd/acl.d/luci-app-spooky-next.json usr/share/luci/menu.d/luci-app-spooky-next.json www/luci-static/resources/view/spooky-next/settings.js'
for f in $files; do
    [ -f "root/$f" ] || { echo "Missing root/$f" >&2; exit 1; }
    [ ! -e "/$f" ] && [ ! -L "/$f" ] || { echo "Refusing overwrite: /$f" >&2; exit 1; }
done
sh -n root/usr/libexec/rpcd/spooky-next
sh -n root/usr/share/spooky-next/config-lib.sh
sh -n root/usr/share/spooky-next/default.conf
created=''
rollback() { rc=$?; trap - EXIT; if [ "$rc" != 0 ]; then for f in $created; do rm -f "/$f"; done; fi; exit "$rc"; }
trap rollback EXIT
for f in $files; do
    mkdir -p "/$(dirname "$f")"
    created="$created $f"
    cp "root/$f" "/$f"
    case "$f" in usr/libexec/rpcd/*) chmod 755 "/$f";; *) chmod 644 "/$f";; esac
done
rm -f /tmp/luci-indexcache
/etc/init.d/rpcd restart
echo 'Next Lab installed. Sign in again: Services > Spooky LED Next Lab.'
echo 'Next Lab RPC: ubus -v list spooky-next'
