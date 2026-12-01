# OpenWrt packages (0.7.0 development)

The SDK recipe produces two architecture-independent packages: `spooky-led` and optional `luci-app-spooky-led`. The two official SDK targets are OpenWrt 24.10.8 (IPK) and 25.12.6 (APK). No kernel modules or compiled target binaries are included. Compatibility with every vendor build is not established.

## Beginner installation

Start with the [English](../guides/START.en.md), [Russian](../guides/START.ru.md) or [Simplified Chinese](../guides/START.zh-CN.md) step-by-step guide for direct downloads and exact package names. This page is the technical SDK reference.

## Obtain packages

Open [Build OpenWrt packages](https://github.com/Farmilarington/Spooky-LED/actions/workflows/packages.yml), select a successful run, and download the artifact for your firmware family. GitHub may require login to download CI artifacts; artifacts expire after 30 days. Extract the ZIP and verify the included SHA256SUMS on your computer. No release assets or signed package feed are published by this workflow.

## Install

Back up `/etc/spooky-led.conf` and stop an existing manually installed service before migrating. Do not mix manual uninstall scripts with package-managed installations. Transfer both packages to /tmp. Use their actual names, not the placeholders below.

OpenWrt 24.10 (opkg):
```sh
opkg update
opkg install /tmp/spooky-led_*.ipk
opkg install /tmp/luci-app-spooky-led_*.ipk
```

OpenWrt 25.12 (apk):
```sh
apk update
apk add --allow-untrusted /tmp/spooky-led-*.apk
apk add --allow-untrusted /tmp/luci-app-spooky-led-*.apk
```

The APK packages are not signed by an already trusted router key. The explicit local-file option above bypasses signature trust for those files only; check the origin and checksums first. Never disable verification globally. Dependencies use the existing official feeds. Do not install APK files with opkg or IPK files with apk.

The package manager may enable the init script automatically; the same mandatory startup guard is used by both package and source installations. Optional trigger and temporarily unavailable ZMS warnings do not prevent startup; unsupported effects may remain dark. Review LED selection and monitoring mode, then run `spooky-led doctor` and restart. LuCI is optional. Its post-install hook restarts rpcd; sign in again if required.

## Remove

Back up the configuration first. Remove the LuCI add-on before the controller using `opkg remove luci-app-spooky-led spooky-led` or `apk del luci-app-spooky-led spooky-led`. Package-manager rules determine preservation of modified conffiles. Do not use manual uninstall scripts on managed files.

## Build from source

On a Linux host with OpenWrt SDK prerequisites, run `bash packaging/build-sdk.sh 24.10.8` or `bash packaging/build-sdk.sh 25.12.6`. The build verifies the pinned official SDK SHA256, stages the canonical source, and writes packages/checksums under dist. Alternatively run `sh packaging/stage-sdk.sh /path/to/sdk` and select both packages in the SDK. No private signing keys are distributed.

Package builds and real-router installation tests are separate from source staging tests.
