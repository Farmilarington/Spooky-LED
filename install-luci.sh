#!/bin/sh
set -eu
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo 'Run as root.' >&2; exit 1; }
[ -f /www/luci-static/resources/luci.js ] && [ -r /usr/share/libubox/jshn.sh ] && [ -x /etc/init.d/rpcd ] || { echo 'Modern LuCI and rpcd required.' >&2; exit 1; }
[ -x /usr/sbin/spooky-led ] && [ -x /etc/init.d/spooky-led ] && [ -f /etc/spooky-led.conf ] || { echo 'Install the base controller: sh install.sh' >&2; exit 1; }
for f in usr/share/spooky-led/config-lib.sh usr/libexec/rpcd/spooky-led; do sh -n "luci/root/$f"; done
put() {
    local f="$1" mode="$2"
    mkdir -p "/$(dirname "$f")"
    cp "luci/root/$f" "/$f"
    chmod "$mode" "/$f"
}
put usr/share/spooky-led/config-lib.sh 644
mkdir -p /usr/share/spooky-led
cp spooky-led.conf /usr/share/spooky-led/default.conf
chmod 644 /usr/share/spooky-led/default.conf
put usr/libexec/rpcd/spooky-led 755
put usr/share/rpcd/acl.d/luci-app-spooky-led.json 644
put usr/share/luci/menu.d/luci-app-spooky-led.json 644
put www/luci-static/resources/view/spooky-led/settings.js 644
rm -f /tmp/luci-indexcache
/etc/init.d/rpcd restart
echo 'Installed. Sign in again if required: Services > Spooky LED.'
echo 'Check RPC registration: ubus -v list spooky-led'
