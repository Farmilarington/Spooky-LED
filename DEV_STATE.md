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

## Development workflow
- Commit directly to `main`, as in the original project history; no new development branches or pull requests. Keep experimental changes isolated from the installed controller, run CI, then perform bounded hardware tests and record evidence in the existing guides.
- The maintainer usually tests over Termius on an iPhone. Provide short, individually copyable BusyBox ash commands, preferably one command per block. Avoid large pasted scripts, heredocs, long chains and Bash-only syntax. For complex tests, commit a reviewed standalone script to `experiments/`, test it in CI and give separate download, syntax-check and execution commands pinned to the exact commit. Explain expected output, side effects and rollback before execution. Stop at failed checks; never ask to paste secrets.

## Versioning
- Current public baseline: `0.7.0`, experimental beta; OpenWrt package release `1`. A commit or isolated experiment is not a new product release. Identify experiments by descriptive test name plus exact commit SHA.
- Milestone-only application versioning: advance only for substantial, coherent feature updates after acceptance gates pass. Keep the third component at zero during the planned development milestones (`0.7.0`, `0.8.0`, `0.9.0`, `1.0.0`); do not introduce routine patch versions. Minor fixes, experiments, documentation and CI changes are tracked in commits and the changelog, not new application versions. Proposed milestones: `0.8.0` adaptive LED hardware/engine integration; `0.9.0` expanded monitoring and unified controller/UI; `1.0.0` first stable release after hardware, migration and packaging validation. These are planning targets, not published releases; adjust scope based on evidence. Document incompatible changes and migrations explicitly.
- Distinguish application version from OpenWrt package revision (`PKG_RELEASE`); packaging-only changes may increment the package revision, and a new application version resets it to 1. Keep package metadata, release notes, public documentation and download references consistent. Use prerelease labels/tags only when the corresponding build and package-manager ordering have been verified; never claim an unpublished release exists.

## 1.0.0 Stable — beginner experience and release gates
The stable product must be usable by an OpenWrt owner who does not understand shell scripts, sysfs, ubus or configuration files. A beginner may copy a short installation command from the official instructions or install verified compatible packages via LuCI; after installation, everyday configuration, preview, application, recovery and service control must work in LuCI without SSH or manual file editing.

### User journey
1. Official website: select language, supported OpenWrt/package-manager version and installation method. Provide permanent versioned download links, checksums, prerequisites, compatibility limits and short individually copyable commands. Never execute an unverified remote script blindly.
2. First-run LuCI wizard: discover hardware and available monitoring sources read-only; suggest safe status LEDs, allow explicit identification/confirmation, and never take ownership of unrelated LEDs automatically. Explain missing capabilities in plain language. Optional plugins must not be required for standalone operation.
3. Choose a visual preset or edit state profiles, monitoring options and night mode. Use capability-dependent controls and hide advanced timing/options by default. Keep the existing visual identity and Russian, English and Simplified Chinese user-facing documentation; localize the production UI.
4. Preview animations in the browser with selected colors/channels and effective fallback; clearly identify the preview as schematic. Offer an optional time-limited physical LED test through the single controller, with automatic restoration of the previous state, cancellation and ownership protection. No impact on routing, VPN, firewall or plugin settings.
5. Apply in one explicit action: validate on the server, check revision and hardware capabilities, save a recoverable configuration and apply via the single service. Confirm actual runtime success; if apply fails, restore the last working config/service state or clearly report recovery failure. No manual restart command. Keep unsaved edits separate; expose discard, reset, restore, start/stop and status in the UI.
6. Everyday operation: show meaningful current state, enabled/available monitors, active effect/backend, warnings and actionable diagnostics. Provide safe support report export without secrets, and guided update/uninstall/recovery instructions.

### Stable acceptance
- End-to-end beginner install, setup, preview, apply, reload/reboot persistence, failed-apply recovery, upgrade and removal tests on real supported hardware and OpenWrt versions. Include one-, two- and three-channel scenarios where verified; document unsupported combinations honestly.
- Prove no competing LED writers, bounded resource usage, graceful missing plugin/trigger/sensor handling, and safe service lifecycle. Preserve preexisting LED behavior on release of ownership where feasible and tested.
- All release assets, package metadata, installation instructions and UI version agree. CI and hardware evidence recorded by exact revision. No 1.0.0 release until these gates pass; a green mock suite alone is insufficient.
- Treat the offline web configurator as a complementary design/preview tool, not a second controller or mandatory step for installation. The installed LuCI interface is the primary apply path.

## Documentation: open development and stable user guide
- Keep the repository and development history public and technically detailed, in the established style: source, experiments, failed and successful tests, exact revisions, hardware observations, limitations, compatibility reports, architecture decisions and regression evidence. Continue updating the existing experiment and hardware guides; do not replace them with simplified marketing material or hide them when 1.0.0 ships.
- Provide a separate, versioned beginner-facing Stable Quick Start, linked prominently from the official website and README, in Russian, English and Simplified Chinese. Keep the stable instructions tied to tested release assets, distinct from main-branch experiments.
- Organize the stable guide as short numbered steps: check compatibility and prerequisites, install the correct package, open LuCI, confirm LEDs, choose a preset, preview, apply, verify, and recover/update/uninstall if necessary. Use screenshots of the actual released UI, short individually copyable commands only where needed, expected results and plain-language troubleshooting. No manual configuration file editing or shell commands for ordinary post-install settings.
- Advanced configuration, CLI reference, developer documentation and experimental test procedures remain separately accessible and fully documented. Link to them without making them required reading for a beginner.
- Preserve the existing repository structure and documentation style; add the stable guide when the real release workflow is validated. Do not present untested installation or UI steps as production-ready.

## Next action
Next Lab client/server Sync validation fix is in main at `b8fefd6c3f5e` and [CI passed](https://github.com/Farmilarington/Spooky-LED/actions/runs/47517393898). Verify the isolated persistence flow on a spare Mi Router 4, using short mobile-friendly commands. Record the exact tested commit and results before connecting the draft to any runtime service.
