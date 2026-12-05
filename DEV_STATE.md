# Spooky LED — development state and roadmap

## Product direction
One lightweight OpenWrt controller, one service and one configuration. Adapt to available hardware and installed plugins; no network, firewall, VPN or plugin configuration changes. LuCI and the offline configurator are interfaces, not independent controllers. Preserve the existing visual identity and three-language public documentation. Experiments are evidence and integration candidates, not separate products. Do not remove historical experiments until their behavior is covered by the unified implementation.

## Baseline
- Main at `bf69fcdc1e50`: experimental 0.7.0 remains untouched; Next Lab saves/restores an isolated draft.
- Existing evidence: [hardware reports](guides/hardware/), [experiments](experiments/README.md), [Sync design](guides/SYNC-ENGINE.md).
- AX3000T: two-channel candidate and live ZMS trial reported successful. Mi Router 4: optional red, bounded procd lifecycle and initial read-only Next Lab UI confirmed; see reports for exact evidence limits.
- Latest baseline [CI](https://github.com/Farmilarington/Spooky-LED/actions/runs/47241769801) passed. Real RPC persistence, long-running supervision and package migration remain unverified.

## Roadmap and acceptance gates
1. **Current: Next Lab persistence.** Align client/server hardware checks; test draft save, reload, restore, revision conflicts, rejected inputs and unchanged production files/service. No hardware writes or service commands from the draft UI.
2. **Hardware capabilities.** Discover readable LED names, brightness and triggers; explicit opt-in ownership; one/two/three channels initially, other layouts only after evidence. No automatic selection of radio or unrelated LEDs. No controllable channel means diagnostic-only mode.
3. **Adaptive renderer.** Reuse proven Kernel/Sync handoff, bounded delays and procd sysfs write workaround; preserve timing and color semantics where possible, report safe fallback when unavailable. No blind dependency installs or competing LED writers.
4. **Independent monitors.** Read-only plugin adapters (start with ZMS/Zapret/Steer), CPU, thermal, reachability and DHCP; consider RAM. Distinguish missing, unknown, healthy and failed; independent sampling, bounded timeouts, hysteresis.
5. **State arbitration.** Independently expiring events, explicit priorities, consistent night-mode behavior, stable rendering without repeated restarts. Add tests for simultaneous faults and unavailable sensors.
6. **Unified service.** Integrate only proven candidates into one controller and one procd service. Validate literal configuration, migrate existing settings, preserve service choices; test crash/restart/boot, cleanup and rollback. Keep package version unchanged until acceptance.
7. **Unified UI.** Single schema source with generated/checked representations, simple setup and advanced controls, capability-based effects and explicit apply.
8. **Release readiness.** Real IPK/APK install, upgrade, removal and reboot on spare devices; record exact revisions, logs and limits. Permanent release assets, checksums and multilingual guides.

## Working rules
Use small reviewable changes and regression tests; preserve working installations; distinguish mocked CI, user-reported observations and log-supported hardware tests. Never simulate a failure by interrupting a production network. No production service replacement until the relevant gates pass. Keep the next action and evidence in this file or linked reports.

## Next action
Review the proposed Next Lab validation fix, confirm CI, then verify the isolated persistence flow on a spare Mi Router 4. Record the exact tested commit and results before connecting the draft to any runtime service.
