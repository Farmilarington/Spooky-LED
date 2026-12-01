# Changelog

## Unreleased — automatic events (0.5.0 development)

- Opt-in CPU, thermal, DHCP lease and ICMP endpoint detectors with priority arbitration, hysteresis and debounce.
- All detectors off by default; old configurations retained. No client identifiers logged.
- Updated browser and LuCI settings, simulated detector tests and multilingual documentation.

- Read-only `leds`, `detect` and `doctor` commands with conservative pair detection.
- LuCI hardware report, suggested LED pair and per-profile trigger compatibility.
- Installer diagnostics before automatic activation; mock sysfs discovery tests.

- Native LuCI page under Services with all configuration fields, service controls and hardware preview.
- Narrow rpcd API with separate read/write ACL, strict server-side field validation and atomic backed-up config writes.
- Optional install/uninstall scripts and CI schema tests.

- Standalone mode for OpenWrt routers without ZMS.
- Safer installer preflight, executable backup and `spooky-led state` command.
- Quick-start instructions and live Pages link in all three languages.
- Mock LED controller tests and exact-commit SHA-1/SHA-256 checkout in CI.

- Standalone, mobile-friendly browser configurator in English, Russian and Simplified Chinese.
- Preview all built-in effects; binary GPIO breathing fallback and adjustable custom patterns.
- Export a complete shell-quoted configuration; copy or download without a backend.
- Core validation and config export tests in CI; existing router controller unchanged.


- Multilingual documentation (English, Russian, Simplified Chinese).
- Repository artwork, issue templates and BusyBox ash syntax workflow.

## 0.1.0 (initial experimental baseline, not a tagged release yet)

- Configurable LED colors, patterns, triggers and manual control.
- Optional ZMS / Zapret / Steer status integration.
- Night mode, external event hooks and OpenWrt procd service.

Hardware compatibility and actual VPN traffic are not independently validated by the syntax workflow.
