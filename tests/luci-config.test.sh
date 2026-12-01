#!/bin/sh
set -eu
. luci/root/usr/share/spooky-led/config-lib.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
load_literals spooky-led.conf
for key in $KEYS; do
    eval "value=\${$key-}"
    valid_value "$key" "$value" || { echo "Invalid shipped default: $key"; exit 1; }
done
valid_value BLUE_LED blue:status
valid_value MONITOR_MODE standalone
if valid_key 'BLUE_LED ORANGE_LED' || valid_value BREATH_MS 49; then exit 1; fi
valid_value BREATH_MS 50
valid_value INTERNET_TARGET 1.1.1.1
if valid_value INTERNET_TARGET "$(printf '1.1.1.1\nfoo')" || valid_value INTERNET_TARGET '1.1.1.1;id'; then exit 1; fi
valid_value NIGHT_START 23:59
valid_value CUSTOM_STEPS '1 100 0 200'
for bad in '../test' 'a/b' 'a;id' 'a$(id)' 'a b'; do
    if valid_value BLUE_LED "$bad"; then exit 1; fi
done
if valid_value FAST_ON_MS 0001 || valid_value FAST_ON_MS 60001 || valid_value FAST_ON_MS '1;id'; then exit 1; fi
if valid_value NIGHT_START 24:00 || valid_value CUSTOM_STEPS '1 100 0 0' || valid_value NORMAL_EFFECT 'anything'; then exit 1; fi
printf '%s\n' "BLUE_LED=\$(touch $tmp/marker)" 'NORMAL_COLOR=white' > "$tmp/config"
load_literals "$tmp/config"
[ ! -e "$tmp/marker" ]
[ "$NORMAL_COLOR" = white ]
if valid_value BLUE_LED "$BLUE_LED"; then exit 1; fi
echo 'LuCI config validation tests passed.'
