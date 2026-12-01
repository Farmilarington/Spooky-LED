#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/include"
touch "$tmp/rules.mk" "$tmp/include/package.mk"
sh packaging/stage-sdk.sh "$tmp"
p="$tmp/package/spooky-led"
cmp spooky-led.sh "$p/files/spooky-led.sh"
cmp spooky-led.conf "$p/files/spooky-led.conf"
cmp LICENSE "$p/files/LICENSE"
cmp luci/root/usr/libexec/rpcd/spooky-led "$p/files/luci/usr/libexec/rpcd/spooky-led"
cmp spooky-led.init "$p/files/spooky-led.init"
grep -q 'spooky-led check' "$p/files/spooky-led.init"
grep -q '+jshn' "$p/Makefile"
sh -n "$p/files/spooky-led.init"
grep -q '^/etc/spooky-led.conf$' "$p/Makefile"
grep -q 'PKGARCH:=all' "$p/Makefile"
if sh packaging/stage-sdk.sh "$tmp" >/dev/null 2>&1; then exit 1; fi
echo 'Package staging tests passed'
