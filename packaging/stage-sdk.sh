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
# Keep the same init script and mandatory startup guard in both installation methods.
sh -n "$dest/files/spooky-led.init"
printf 'Staged %s\n' "$dest"
