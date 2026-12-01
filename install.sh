#!/bin/sh
# Запуск из распакованного каталога на OpenWrt от root.
set -e
cd "$(dirname "$0")"
# Не удаляем старые скрипты /root. Сохраняем старую службу отдельно.
if [ -f /etc/init.d/spooky-led ]; then
    [ -f /root/spooky-led-init.bak ] || cp /etc/init.d/spooky-led /root/spooky-led-init.bak
    /etc/init.d/spooky-led stop || :
fi
cp spooky-led.sh /usr/sbin/spooky-led
chmod 755 /usr/sbin/spooky-led
if [ ! -e /etc/spooky-led.conf ]; then
    cp spooky-led.conf /etc/spooky-led.conf
    chmod 600 /etc/spooky-led.conf
fi
cp spooky-led.init /etc/init.d/spooky-led
chmod 755 /etc/init.d/spooky-led
/etc/init.d/spooky-led enable
/etc/init.d/spooky-led start
