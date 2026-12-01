# Spooky LED

![Spooky LED — Give your router a heartbeat](assets/banner.svg)

[![OpenWrt](https://img.shields.io/badge/OpenWrt-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/) ![Shell](https://img.shields.io/badge/Shell-ash-4EAA25) ![Status](https://img.shields.io/badge/status-experimental-orange) ![AI](https://img.shields.io/badge/AI-assisted-blueviolet)

[![CI](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml/badge.svg)](https://github.com/Farmilarington/Spooky-LED/actions/workflows/syntax.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-CN.md)

Give your OpenWrt router a heartbeat: LED effects, optional ZMS / Zapret / Steer status, local detectors, night mode and presets.

**Experimental beta 0.7.0.** OpenWrt only, not stock firmware. Requires two distinct controllable LED channels. CI and both package builds passed; physical installation and LuCI integration are not yet fully verified. Back up your router first.

## Start here

### Choose your installation

| Firmware / goal | Download | Guide |
| --- | --- | --- |
| OpenWrt 24.10 / opkg | [Download IPK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15495655871) | [IPK instructions](guides/START.en.md#ipk) |
| OpenWrt 25.12 / apk | [Download APK ZIP](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218/artifacts/15494507962) | [APK instructions](guides/START.en.md#apk) |
| Other / no package manager / no GitHub account | [Download tested source ZIP](https://github.com/Farmilarington/Spooky-LED/archive/4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b.zip) | [Source instructions](guides/START.en.md#source) |
| Just try the effects | [Open configurator](https://farmilarington.github.io/Spooky-LED/) | No installation |

Package ZIPs contain the controller, optional LuCI package and SHA256SUMS. GitHub sign-in is required for Actions artifact downloads; these particular artifacts expire on 31 December 2026. If unavailable, use the [build page](https://github.com/Farmilarington/Spooky-LED/actions/runs/46661613218) or the permanent source archive above. No formal release or trusted package feed is published yet.

**After installation:** open LuCI → Services → Spooky LED, select your LED channels and monitoring mode, save, then restart. [Full first-start instructions](guides/START.en.md#setup).

[Step-by-step guide](guides/START.en.md) · [All settings and effects](guides/REFERENCE.en.md) · [Build guide](packaging/README.md) · [Report a problem](https://github.com/Farmilarington/Spooky-LED/issues/new/choose) · [Changelog](CHANGELOG.md)

[License: MIT](LICENSE). Unofficial AI-assisted project (ChatGPT/OpenAI), provided as-is.
