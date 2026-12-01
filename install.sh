#!/bin/sh
# Запуск из распакованного каталога на OpenWrt от root.
set -e
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo 'Run as root.' >&2; exit 1; }
[ -d /sys/class/leds ] && [ -f /etc/rc.common ] || { echo 'OpenWrt required.' >&2; exit 1; }
for f in spooky-led.sh spooky-led.conf spooky-led.init; do
    [ -s "$f" ] && sh -n "$f" || { echo "Invalid or missing: $f" >&2; exit 1; }
done
if [ -f /etc/spooky-led.conf ]; then
    sh -n /etc/spooky-led.conf || { echo 'Existing configuration has invalid syntax.' >&2; exit 1; }
fi
umask 077
# Preserve service choices on upgrades; fresh installs may start after validation.
was_installed=0; was_enabled=0; was_running=0
if [ -f /etc/init.d/spooky-led ]; then
    was_installed=1
    /etc/init.d/spooky-led enabled >/dev/null 2>&1 && was_enabled=1
    /etc/init.d/spooky-led running >/dev/null 2>&1 && was_running=1
fi
# Preserve existing executable and service before upgrading.
if [ -f /usr/sbin/spooky-led ]; then
    cp /usr/sbin/spooky-led /root/spooky-led-bin.bak
fi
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
/usr/sbin/spooky-led doctor || :
if /usr/sbin/spooky-led check; then
    if [ "$was_installed" = 0 ] || [ "$was_enabled" = 1 ]; then
        /etc/init.d/spooky-led enable
    fi
    if [ "$was_installed" = 0 ] || [ "$was_running" = 1 ]; then
        /etc/init.d/spooky-led start
    fi
else
    printf '%s\n' 'Mandatory startup checks failed; service not started.' 'Use spooky-led leds / detect, edit /etc/spooky-led.conf, then enable and start manually.'
fi
printf '%s\n' 'Spooky LED installed. Config: /etc/spooky-led.conf' 'Use MONITOR_MODE=standalone without ZMS; restart after editing.'
