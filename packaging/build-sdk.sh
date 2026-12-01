#!/bin/bash
set -euo pipefail
version=$1
case "$version" in
  24.10.8)
    file=openwrt-sdk-24.10.8-x86-64_gcc-13.3.0_musl.Linux-x86_64.tar.zst
    sum=ac4a0405d2eea821b06f93c14ba13ffa90ad0457648903df7dde02570027ab21
    ext=ipk ;;
  25.12.6)
    file=openwrt-sdk-25.12.6-x86-64_gcc-14.3.0_musl.Linux-x86_64.tar.zst
    sum=1864152619092e781fa36a401960c8e9ae42d6a364c44ee5f0b197ca5f3c0fcc
    ext=apk ;;
  *) echo "Unsupported SDK version" >&2; exit 2 ;;
esac
repo=$(pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
curl --fail --location --retry 3 "https://downloads.openwrt.org/releases/$version/targets/x86/64/$file" -o "$file"
printf '%s  %s\n' "$sum" "$file" | sha256sum -c -
tar --zstd -xf "$file"
sdk=$(find "$work" -mindepth 1 -maxdepth 1 -type d -name 'openwrt-sdk-*' -print -quit)
[ -n "$sdk" ]
sh "$repo/packaging/stage-sdk.sh" "$sdk"
cd "$sdk"
./scripts/feeds update -a
./scripts/feeds install -a
# Select only the two packages. Build the script-only package recipe directly,
# avoiding compilation of unrelated target binaries.
printf 'CONFIG_PACKAGE_spooky-led=m\nCONFIG_PACKAGE_luci-app-spooky-led=m\n' >> .config
make defconfig
grep -q '^CONFIG_PACKAGE_spooky-led=m' .config
grep -q '^CONFIG_PACKAGE_luci-app-spooky-led=m' .config
make -r -C package/spooky-led TOPDIR="$sdk" compile V=s
out="$repo/dist/$version"
mkdir -p "$out"
find bin -type f \( -name "spooky-led*.$ext" -o -name "luci-app-spooky-led*.$ext" \) -exec cp {} "$out/" \;
# Reject empty or partial builds. No architecture-specific binaries expected.
find "$out" -maxdepth 1 -name "spooky-led*.$ext" | grep -q .
find "$out" -maxdepth 1 -name "luci-app-spooky-led*.$ext" | grep -q .
(cd "$out" && sha256sum *."$ext" > SHA256SUMS)
ls -lh "$out"
