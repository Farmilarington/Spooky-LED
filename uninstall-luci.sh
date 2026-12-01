#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || exit 1
rm -f /usr/libexec/rpcd/spooky-led \
 /usr/share/spooky-led/config-lib.sh /usr/share/spooky-led/default.conf \
 /usr/share/rpcd/acl.d/luci-app-spooky-led.json \
 /usr/share/luci/menu.d/luci-app-spooky-led.json \
 /www/luci-static/resources/view/spooky-led/settings.js /tmp/luci-indexcache
/etc/init.d/rpcd restart
echo 'LuCI add-on removed. Controller and configuration retained.'
