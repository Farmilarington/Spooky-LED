# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

A configurable LED controller for OpenWrt routers, with optional ZMS / Zapret / Steer integration. Originally designed for Xiaomi AX3000T; other routers can use their own LED names and supported triggers.

## Features

- Configurable colors and animations, custom patterns and manual control.
- Automatic VPN status and Zapret strategy testing indication.
- Night mode, event hooks and OpenWrt service autostart.

[Download ZIP](https://github.com/Farmilarington/Spooky-LED/archive/refs/heads/main.zip) · [Report a bug](https://github.com/Farmilarington/Spooky-LED/issues/new/choose)

## Package-manager installation (experimental)

[APK/IPK build and installation guide](packaging/README.md) · [CI package builds](https://github.com/Farmilarington/Spooky-LED/actions/workflows/packages.yml). Use IPK with OpenWrt 24.10 and APK with 25.12; download only successful matching artifacts. Source installation below remains available. Package installation on physical routers is not yet verified.

## Installation

### Quick start from the router

Run in SSH as root. The archive is downloaded and extracted before executing the installer, so you can inspect the code first:

```sh
cd /tmp
wget -O spooky-led.tar.gz https://github.com/Farmilarington/Spooky-LED/archive/refs/heads/main.tar.gz
tar -xzf spooky-led.tar.gz
cd Spooky-LED-main
sh install.sh
```

[Open the online configurator](https://farmilarington.github.io/Spooky-LED/). If ZMS is not installed, set `MONITOR_MODE=standalone` in `/etc/spooky-led.conf` and restart the service. In standalone mode the normal profile, night schedule and external events work without `ubus` calls to ZMS. Use `spooky-led state` to inspect the current automatic state.


Download the repository or release archive, extract it and transfer the files to your OpenWrt router (SCP/SFTP). Open the extracted directory in an SSH session as root and run:

```sh
sh install.sh
```

The installer preserves the configuration. On a fresh install it enables and starts the service if mandatory checks pass; on upgrades it preserves existing service choices. Stop other custom LED controllers first. Automatic status monitoring requires ZMS with the relevant APIs; manual effects do not require ZMS.

## Hardware discovery and diagnostics

`spooky-led leds` lists LED names, brightness limits and kernel triggers. `spooky-led detect` suggests a pair only when exactly one suitable blue and amber/yellow/orange status channel is found; it never changes configuration. `spooky-led doctor` checks the saved profiles against the available triggers and reports missing ZMS support. Mandatory startup checks validate the LED pair and core polling settings. Optional trigger or ZMS warnings do not block startup. Manual upgrades preserve the existing running and autostart choices. In LuCI, review the detected pair and compatibility report, save explicitly, then restart. Two distinct LED channels are still required; an unsupported color or trigger must be reconfigured manually.

## Optional LuCI interface

Install the base controller, then run `sh install-luci.sh` from the extracted archive. In LuCI, open **Services → Spooky LED**. Manage profiles, settings, service and physical LED preview. This restarts rpcd during installation; log in again if needed. [Details and removal](luci/README.md). Experimental; real-device integration testing is pending.

## Configuration

### Visual configurator

[Download the standalone configurator](https://raw.githubusercontent.com/Farmilarington/Spooky-LED/main/docs/index.html) (save as `index.html` and open in a browser), or open `docs/index.html` from the ZIP. Choose an event, color and effect, preview it, adjust timings and download `spooky-led.conf`. English, Russian and Chinese are available. No server, router connection or login is required. Back up your old configuration, copy the new file to `/etc/spooky-led.conf` and restart the service. GitHub Pages can optionally serve the `main` branch `/docs` folder.


Edit `/etc/spooky-led.conf`. The default profile is:

```sh
NORMAL_COLOR=blue
NORMAL_EFFECT=heartbeat
TESTING_COLOR=white
TESTING_EFFECT=breath
ERROR_COLOR=orange
ERROR_EFFECT=fast
PRIORITY=error
POLL_SECONDS=10
```

Restart the service after editing: `/etc/init.d/spooky-led restart`.

For other routers, set `BLUE_LED` and `ORANGE_LED` to names under `/sys/class/leds/`. The two channels are independent; `white` enables both, and the actual color depends on hardware. `REQUIRE_VPN=0` monitors Steer without requiring its main VPN.

## Appearance presets

Choose Heartbeat, Ghost, Stealth, Cyberpunk, Minimal or Network Monitor in LuCI or the online configurator. Export appearance as JSON or paste a shared preset. Imports accept only LED colors, effects and timings; hardware names, VPN settings, detector switches and network addresses stay unchanged. Presets update the form only; review and save explicitly. Network Monitor requires the netdev trigger. RGB hardware is not supported by this two-channel controller.

## Effects

| Effect | Description |
| --- | --- |
| `steady` | Constant light |
| `heartbeat` | Heartbeat |
| `breath` | Breathing or pulse-wave fallback |
| `wave` | Variable-length pulse wave |
| `slow` | Slow blink |
| `fast` | Fast blink |
| `double` | Double flash |
| `triple` | Triple flash |
| `pulse` | Short pulse |
| `alternate` | Alternating channels |
| `custom` | Custom pattern |
| `morse` | SOS |
| `timer` | Configurable timer |
| `netdev` | Network activity |
| `wifi-rx / wifi-tx` | Wi-Fi RX / TX |
| `wifi-assoc / wifi-radio` | Wi-Fi association / radio |
| `wifi-tpt` | Wi-Fi throughput activity |
| `activity` | CPU activity (if supported) |
| `off` | Off |

### Custom patterns and night mode

Pairs represent on/off (1/0) and duration in milliseconds. Empty night times disable the schedule.

```sh
TESTING_COLOR=white
TESTING_EFFECT=custom
CUSTOM_STEPS='1 150 0 150 1 300 0 150 1 600 0 800'
NIGHT_START='23:00'
NIGHT_END='07:00'
```

## Manual control

```sh
/etc/init.d/spooky-led stop
spooky-led show white wave
spooky-led show orange fast
spooky-led show blue heartbeat
/etc/init.d/spooky-led start
```

## Automatic detectors (opt-in)

Enable `DETECT_CPU`, `DETECT_THERMAL`, `DETECT_DEVICE` or `DETECT_INTERNET` by setting them to `1` in the config, LuCI or the browser configurator. All are off by default, including network probes. CPU uses `/proc/stat` deltas (default 85%); thermal uses the highest readable Linux thermal zone (default 80°C). Both have 5-point hysteresis. Device alerts compare current dnsmasq DHCP leases with the previous sample; they do not detect static-IP or all live clients. Existing leases do not trigger on startup. ICMP checks the configurable IPv4 endpoint (default 1.1.1.1) every 30 seconds or longer depending on controller polling, with two consecutive failures/recoveries required. It does not prove general internet or VPN availability. Priority: ZMS error/testing/unknown → thermal → internet → CPU → new lease → external event → night → normal. Detectors only run during normal monitoring state. No client identifiers are written to logs or disk by these detectors. Upgrade preserves existing config; missing options default to off.

## Event hooks

`spooky-led event ssh 30` requests an SSH indication for 30 seconds; `spooky-led clear-event` clears it. External scripts can trigger `ssh`, `internet`, `cpu`, `thermal`, `security`, `device`, `update` and `strategy`. These commands are external hooks; CPU, thermal, device and internet also have optional automatic detectors. Optional strategy-change detection is enabled with `STRATEGY_ALERT_SECONDS`. Higher-priority automatic states can override events.

## Uninstall

The configuration remains in `/etc/spooky-led.conf`.

```sh
/etc/init.d/spooky-led stop
/etc/init.d/spooky-led disable
rm -f /etc/init.d/spooky-led /usr/sbin/spooky-led
rm -f /tmp/spooky-led.event
/etc/init.d/led restart
```

## Notes

- GPIO LEDs with binary brightness use a pulse wave instead of smooth breathing. Available effects depend on kernel triggers.
- VPN status comes from Steer, not an independent traffic test or kill switch.
- Back up your router configuration before installation. The complete package has not been hardware-tested.

## Disclaimer

User-directed project; source code and documentation generated with ChatGPT (OpenAI). Unofficial, experimental software provided as-is.

[Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md)
