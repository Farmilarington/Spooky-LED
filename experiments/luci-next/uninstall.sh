#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || exit 1
rm -f /usr/libexec/rpcd/spooky-next /usr/share/rpcd/acl.d/luci-app-spooky-next.json /usr/share/luci/menu.d/luci-app-spooky-next.json /www/luci-static/resources/view/spooky-next/settings.js /tmp/luci-indexcache
/etc/init.d/rpcd restart
echo 'Next Lab removed; existing controller and settings retained.'
