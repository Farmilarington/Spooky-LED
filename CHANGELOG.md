# Changelog

## Unreleased — appearance presets (0.7.0 development)

- Public compatibility center with explicit evidence levels, searchable models, localized offline report builder, read-only diagnostic commands and GitHub issue template. No full hardware compatibility claims or controller changes.

- Dedicated localized website installation page with firmware selection, verified CI download links, artifact expiry guard, no-account source fallback, exact filenames and next steps. No controller changes.

- Unified original SVG identity, six preset icons, new README banner, favicon, matching offline/LuCI marks. Download links refreshed to successful 0.7.0 builds containing the redesigned LuCI; no controller changes.

- LuCI usability: simple style cards, signal meanings, hardware selection and explicit save/restart, with advanced options collapsed. Tested against mocked RPC in three languages; no controller or RPC changes.

- Redesigned browser configurator as a three-screen setup wizard with explicit hardware selection, event preview, readable download summary and install guide. No controller or package changes.

- Usability: preset cards with localized use cases and short fictional lore, standalone-first browser setup, expandable advanced controls and direct first-start guide links. No controller changes or version bump.

- Documentation: concise multilingual download entry points, pinned tested source archive, exact package filenames, beginner installation / setup / removal guides and separate reference manuals.

- Maintenance: unify startup checks across installation methods; preserve manual upgrade service choices, limit crash respawns, declare LuCI jshn dependency and align validation.
- Regression tests for ZMS priorities, missing optional triggers, and invalid manual effects. No version bump.

- Six appearance presets in LuCI and offline browser configurator.
- Versioned JSON import/export with allowlisted fields and validation; no automatic save or hardware/network changes.
- Shared schema parity tests and package version bump.

- OpenWrt SDK recipes for separate controller and LuCI packages, with conffile metadata and guarded package service startup.
- GitHub Actions SDK builds for IPK (24.10.8) and APK (25.12.6) with pinned SDK checksums and downloadable CI artifacts.
- Staging tests, package installation guide and multilingual links. Physical package installation remains unverified.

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
