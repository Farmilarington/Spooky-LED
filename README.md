# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

Give your OpenWrt router a heartbeat: LED effects, optional ZMS / Zapret / Steer status, local detectors, night mode and presets.

**Experimental beta 0.7.0.** OpenWrt only, not stock firmware. Requires two distinct controllable LED channels. CI and both package builds passed; physical installation and LuCI integration are not yet fully verified. Back up your router first.

## Start here

[**Install Spooky LED →**](https://farmilarington.github.io/Spooky-LED/install.html?lang=en) · [Router compatibility / report a test](https://farmilarington.github.io/Spooky-LED/compatibility.html?lang=en)

### Choose your installation

| Firmware / goal | Download | Guide |
| --- | --- | --- |
| OpenWrt 24.10 / opkg | [Download IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15530806173) | [IPK instructions](guides/START.en.md#ipk) |
| OpenWrt 25.12 / apk | [Download APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242/artifacts/15528112932) | [APK instructions](guides/START.en.md#apk) |
| Other / no package manager / no GitHub account | [Download tested source ZIP](https://github.com/Farmilarington/Spooky-LED/archive/11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819.zip) | [Source instructions](guides/START.en.md#source) |
| Just try the effects | [Open configurator](https://farmilarington.github.io/Spooky-LED/) | No installation |

Package ZIPs contain the controller, optional LuCI package and SHA256SUMS. GitHub sign-in is required for Actions artifact downloads; these particular artifacts expire on 31 December 2026. If unavailable, use the [build page](https://github.com/Farmilarington/Spooky-LED/actions/runs/46725535242) or the permanent source archive above. No formal release or trusted package feed is published yet.

**After installation:** open LuCI → Services → Spooky LED, select your LED channels and monitoring mode, save, then restart. [Full first-start instructions](guides/START.en.md#setup).

<details>
<summary>Six presets and their stories</summary>

## Find your style

<img src="assets/presets/heartbeat.svg" width="30" height="30" alt=""> **Heartbeat** — The everyday choice. Blue heartbeat, white testing, fast orange warning.

*Something in the machine is alive.*

<img src="assets/presets/ghost.svg" width="30" height="30" alt=""> **Ghost** — For a calmer setup. White breathing, white testing wave, double orange error flash.

*The ghost is in the shell.*

<img src="assets/presets/stealth.svg" width="30" height="30" alt=""> **Stealth** — For bedrooms and dark setups. Normal and testing stay dark; a short orange pulse signals an error.

*Seen by nobody. Listening to nothing but its own status.*

<img src="assets/presets/cyberpunk.svg" width="30" height="30" alt=""> **Cyberpunk** — For a custom desk or field rig. Irregular blue pulses, white testing wave, triple orange error flash.

*Night City called. Your router declined the connection.*

<img src="assets/presets/minimal.svg" width="30" height="30" alt=""> **Minimal** — For people who want readable status without constant flashing. Solid blue, slow white testing, solid orange error.

*Less light, more signal.*

<img src="assets/presets/network-monitor.svg" width="30" height="30" alt=""> **Network Monitor** — For watching interface link/activity. Blue netdev, white testing heartbeat, fast orange error. Requires the netdev trigger.

*A heartbeat measured in packets.*

Presets change the four main profiles, not the monitoring mode or additional event profiles. White enables both channels; actual color depends on hardware. Stealth is not a universal lights-off switch. Network Monitor requires netdev.

</details>

[Step-by-step guide](guides/START.en.md) · [All settings and effects](guides/REFERENCE.en.md) · [Build guide](packaging/README.md) · [Report a problem](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) · [Changelog](CHANGELOG.md)

[License: MIT](LICENSE). Unofficial AI-assisted project (ChatGPT/OpenAI), provided as-is.
