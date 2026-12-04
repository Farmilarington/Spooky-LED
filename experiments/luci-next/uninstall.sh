#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || exit 1
rm -f /usr/share/spooky-next/config-lib.sh /usr/share/spooky-next/default.conf /usr/libexec/rpcd/spooky-next /usr/share/rpcd/acl.d/luci-app-spooky-next.json /usr/share/luci/menu.d/luci-app-spooky-next.json /www/luci-static/resources/view/spooky-next/settings.js /tmp/luci-indexcache
/etc/init.d/rpcd restart
echo 'Next Lab removed; existing controller and /etc/spooky-next.conf(.bak) retained.'
