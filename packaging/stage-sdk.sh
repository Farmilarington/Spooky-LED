#!/bin/sh
# Copy the canonical source tree to a clean SDK package directory.
set -eu
[ "$#" -eq 1 ] || { echo "Usage: $0 /path/to/openwrt-sdk" >&2; exit 2; }
src=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
sdk=$(CDPATH= cd -- "$1" && pwd)
[ -f "$sdk/rules.mk" ] && [ -f "$sdk/include/package.mk" ] || { echo 'OpenWrt SDK not found.' >&2; exit 1; }
dest="$sdk/package/spooky-led"
[ ! -e "$dest" ] || { echo "Refusing to overwrite $dest; use a clean SDK." >&2; exit 1; }
mkdir -p "$dest/files"
cp "$src/packaging/openwrt/Makefile" "$dest/Makefile"
for f in spooky-led.sh spooky-led.conf spooky-led.init LICENSE; do
    cp "$src/$f" "$dest/files/$f"
done
cp -R "$src/luci/root" "$dest/files/luci"
# Only package installation uses this extra guard, including the default
# OpenWrt post-install service start. No automatic LED writes on invalid setup.
sed '/^start_service() {/a\
    /usr/sbin/spooky-led doctor >/dev/null 2>\&1 || { logger -t spooky-led "Service not started: check spooky-led doctor"; return 0; }' \
    "$src/spooky-led.init" > "$dest/files/spooky-led.init"
sh -n "$dest/files/spooky-led.init"
printf 'Staged %s\n' "$dest"
