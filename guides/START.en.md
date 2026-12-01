# Installation and first start

[Back to downloads](../README.md) · [Русский](START.ru.md) · [简体中文](START.zh-CN.md)

You do not need to flash firmware or install ZMS. You do need OpenWrt, administrator access, two controllable physical LED channels and enough free storage. Use a spare router for the first test.

## 1. Before installing

1. Connect your phone or computer to the router LAN/Wi-Fi. Open its usual LuCI address (often http://192.168.1.1). Do not use that example if your router has another IP.
2. In LuCI, open **System → Backup / Flash Firmware → Generate archive** and save the backup to your device. This is a settings backup, not a complete firmware image. Stop other custom LED controllers if installed.
3. Check the OpenWrt version on the Status/Overview page, or connect via SSH and run:

```sh
cat /etc/openwrt_release
command -v apk
command -v opkg
ls /sys/class/leds
df -h /overlay
```

SSH means a terminal connected to the router. On Windows use PowerShell or PuTTY; on macOS/Linux use Terminal; on a phone use an SSH client. Example (replace the IP):

```sh
ssh root@192.168.1.1
```

Verify the host fingerprint on first connection. Enter the router administrator password; typed password characters are not displayed. Run router commands only after the router shell prompt appears. Commands marked **on your computer** are run locally, not in the router shell.

If updating an existing Spooky LED installation, make a separate backup before continuing:

```sh
if [ -f /etc/spooky-led.conf ]; then
  cp -p /etc/spooky-led.conf /root/spooky-led-before-install.conf
fi
```

Choose one installation method below. Do not mix package-managed and manual installations. If migrating between methods, back up and remove the previous installation first.

<a id="ipk"></a>
## 2A. IPK — OpenWrt 24.10 (recommended with LuCI)

1. [Download the IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15495655871), sign in to GitHub if required, and extract it. See [the build](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218) if the direct link fails. If the artifact expired, use method 2C.
2. Check SHA256SUMS against the package files before installing. On Linux/macOS, run `sha256sum -c SHA256SUMS` (or `shasum -a 256 -c SHA256SUMS` on macOS) inside the extracted folder; on Windows use `Get-FileHash -Algorithm SHA256` for each file and compare the values.
3. In LuCI open **System → Software** and click **Update lists**. Then choose **Upload Package**, select `spooky-led_0.7.0-r1_all.ipk`, upload and install it. Do not upload the ZIP or force installation if an error appears.
4. Repeat for `luci-app-spooky-led_0.7.0-r1_all.ipk` if you want the web interface. Reopen LuCI; log in again if required.

If you prefer SSH, transfer the two packages and SHA256SUMS to /tmp with an SCP client (WinSCP in SCP mode, for example), or run **on your computer**, from the extracted folder:

```sh
scp -O spooky-led_0.7.0-r1_all.ipk luci-app-spooky-led_0.7.0-r1_all.ipk SHA256SUMS root@192.168.1.1:/tmp/
```

Then connect via SSH and run **on the router**:

```sh
cd /tmp
sha256sum -c SHA256SUMS && opkg update && \
  opkg install ./spooky-led_0.7.0-r1_all.ipk ./luci-app-spooky-led_0.7.0-r1_all.ipk
```

For controller-only use, omit the second package from the install command.

<a id="apk"></a>
## 2B. APK — OpenWrt 25.12 (SSH)

1. [Download the APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15494507962) and extract it. The download requires a GitHub account; [build page](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218). If expired, use method 2C.
2. Transfer the two APK files and SHA256SUMS to /tmp on the router (SCP mode, e.g. WinSCP). From the extracted folder, run **on your computer**:

```sh
scp -O spooky-led-0.7.0-r1.apk luci-app-spooky-led-0.7.0-r1.apk SHA256SUMS root@192.168.1.1:/tmp/
```

3. Connect via SSH and run **on the router**:

```sh
cd /tmp
sha256sum -c SHA256SUMS && apk update && \
  apk add --allow-untrusted ./spooky-led-0.7.0-r1.apk ./luci-app-spooky-led-0.7.0-r1.apk
```

The local packages are not signed by a router-trusted key. The explicit `--allow-untrusted` applies to this install command; do not change global verification settings. Verify the source and checksums; checksums alone do not authenticate a publisher. Some LuCI builds cannot install unsigned local APK files, so use SSH. For controller-only use, omit the second APK.

<a id="source"></a>
## 2C. Install from source — no GitHub account needed

Use this method if packages are unavailable or your firmware uses a different package manager/version. Compatibility outside the tested SDK families is not established. Connect via SSH to the router, ensure it has internet access, then run:

```sh
cd /tmp
work=$(mktemp -d /tmp/spooky-install.XXXXXX) && cd "$work" && \
  wget -O spooky-led.tar.gz https://github.com/Farmilarington/Spooky-LED/archive/4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b.tar.gz && \
  tar -xzf spooky-led.tar.gz && cd Spooky-LED-4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b
```

This downloads the exact source revision used for the successful package builds, not a moving branch. The first block only downloads and extracts files. Inspect them before running the next block:

```sh
sh install.sh
```

 The installer preserves existing config. If you also have modern LuCI installed, run in the same extracted folder:

```sh
sh install-luci.sh
```

If the router cannot download from GitHub, [download the TAR.GZ](https://github.com/Farmilarington/Spooky-LED/archive/4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b.tar.gz) on your phone/computer, rename it to `spooky-led.tar.gz`, transfer it to /tmp on the router via SCP, and run:

```sh
cd /tmp
work=$(mktemp -d /tmp/spooky-install.XXXXXX) && cd "$work" && \
  tar -xzf /tmp/spooky-led.tar.gz && cd Spooky-LED-4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b && \
  sh install.sh
```

Then optionally run `sh install-luci.sh` as above.

Already downloaded the source ZIP? Extract it on your computer, rename the extracted folder to `spooky-led-install`, copy that entire folder to `/tmp/` on the router with an SCP client, then run `cd /tmp/spooky-led-install && sh install.sh` over SSH. No second download is required.

<a id="setup"></a>
## 3. First setup

1. In LuCI open **Services → Spooky LED**. If the menu is missing, sign out and back in; verify the add-on is installed. Do not confuse this page with System → LED Configuration.
2. Under Settings, choose two distinct physical LED channels. On AX3000T the usual names are `blue:status` and `yellow:status`. On other models use the detected-pair button if offered or select manually. Do not select Wi-Fi radio LEDs. If the device has only one LED or no valid pair, stop here; this version does not support it.
3. Set `MONITOR_MODE`: `standalone` without ZMS, `zms` only if you have compatible ZMS/Steer. Leave the other defaults initially.
4. Pick Heartbeat or Minimal. Review hardware diagnostics and missing triggers. A color called white enables both channels; actual color depends on hardware.
5. In the redesigned interface click **Save and restart**; in the older interface click **Save configuration**, then **Restart**. Enable autostart if desired. Use Save only to leave a stopped service stopped. Check the service status and LED.

No LuCI? Run the read-only commands:

```sh
spooky-led leds
spooky-led detect
spooky-led doctor
spooky-led check
```

Edit the file using `vi /etc/spooky-led.conf` (press i to edit, Esc then :wq and Enter to save). Adjust BLUE_LED, ORANGE_LED and MONITOR_MODE as described above; if MONITOR_MODE is missing, add it. Then run:

```sh
spooky-led check && /etc/init.d/spooky-led enable && /etc/init.d/spooky-led restart
/etc/init.d/spooky-led status
```

A failed doctor check can mean optional triggers are missing; a failed check command means the mandatory startup checks did not pass. Fix the issue before starting.

## 4. Use it

The online configurator is a three-screen setup wizard: Style → Router → Download. Select AX3000T to fill its default LED names or Other to enter two physical LED names. Choose No / not sure if you do not use ZMS. It starts in standalone mode. Select a style card, confirm your monitoring mode and two physical LED names, then download. Expand Advanced settings for the full form or JSON preset sharing. Existing router configs are not read by the site.

- **Presets:** click a style card → Save and restart (older interface: Apply preset first). Export/import appearance JSON; this is not a full router backup.
- **Effects:** change each profile's color and effect; save and restart. For hardware preview stop the automatic service first, then choose Preview; start again when finished.
- **Detectors:** leave disabled initially. Enable individually only after normal LED operation is confirmed. ICMP probes an external IP if enabled; DHCP alerts do not represent every connected device.
- **Online configurator:** [open the site](https://farmilarington.github.io/Spooky-LED/) to preview and export a complete config. It does not communicate with the router. Back up the current config before replacing it, upload the generated file as /tmp/spooky-led.conf and then use SSH: `cp /tmp/spooky-led.conf /etc/spooky-led.conf && chmod 600 /etc/spooky-led.conf`. Review LED names and mode before restart.

Manual LED preview via SSH (only when the service is stopped, and if these triggers are available):

```sh
/etc/init.d/spooky-led stop
spooky-led show blue steady
spooky-led show orange fast
spooky-led show white breath
/etc/init.d/spooky-led start
```

## 5. Problems or removal

If the LED is wrong, stop Spooky LED and restore configured OpenWrt LED rules (if the standard LED service exists):

```sh
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
[ ! -x /etc/init.d/led ] || /etc/init.d/led restart
```

For troubleshooting, run `spooky-led doctor`, `spooky-led state` and `logread -e spooky-led`. The state command reports the monitoring base state, not the current LED animation. Share model, OpenWrt version and sanitized output in [Issues](https://github.com/Farmilarington/Spooky-LED/issues/new/choose); never publish VPN secrets or full configuration backups.

Remove package-managed installations using the matching package manager (remove only installed packages):

```sh
opkg remove luci-app-spooky-led spooky-led
```

or

```sh
apk del luci-app-spooky-led spooky-led
```

For source installation, return to the extracted source directory and remove the LuCI add-on only if present, then remove the controller:

```sh
sh uninstall-luci.sh  # only if you installed the optional LuCI add-on
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
rm -f /etc/init.d/spooky-led /usr/sbin/spooky-led /tmp/spooky-led.event
[ ! -x /etc/init.d/led ] || /etc/init.d/led restart
```

The manual removal leaves the configuration. Back it up before package removal; package-manager conffile behavior may differ. More: [all effects and settings](REFERENCE.en.md), [package details](../packaging/README.md), [LuCI notes](../luci/README.md).
