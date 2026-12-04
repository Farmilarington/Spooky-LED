# Spooky Sync Engine — proposed design

Status: isolated finite prototype visually tested on Mi Router 4 and AX3000T; not integrated into the released controller. Hardware evidence: [Mi Router 4](hardware/mi-router-4.md).

## Scope

Keep existing kernel-trigger behavior for individual LEDs. Add an opt-in shared software scheduler for coordinated multi-channel timed effects, starting with white wave, breath, heartbeat and blinking on the existing two-channel controller. Third-channel support is a later milestone, not part of this initial change. Do not change the default backend, package version, or existing config schema until the prototype is tested.

## Backend requirements

- One worker owns all selected physical status LEDs while a timed effect is running. Stop and reap the old worker before handing ownership to a new effect; never run two schedulers against the same channels.
- Set selected triggers to none before starting software writes. Leave unrelated radio and Ethernet LEDs alone. Do not claim atomic GPIO writes: sequential sysfs writes can still have short timing skew.
- Validate channel names, distinct channels, maximum brightness, supported effect, all durations and the total sequence before making changes. Binary channels use 0/max only.
- Probe a working subsecond delay helper before starting. On the tested Mi Router 4, /usr/libexec/sleep-coreutils worked; stock BusyBox sleep rejected fractions and usleep was absent. Prefer an explicit tested helper rather than assuming a BusyBox configuration. Do not install dependencies automatically. Abort on any failed delay/write; never fall back to a busy loop.
- On TERM/INT, normal completion, or failure, stop writes and clear owned LEDs. Test signal handling during sleep; the maximum delay and stop latency must be bounded and measured. SIGKILL cannot run cleanup; the owner must clear channels after reaping an unexpectedly exited worker.
- Keep network monitoring separate from animation scheduling. A timed effect must not block status polling. Avoid restarting the worker each poll when the effect is unchanged. Do not rely on an unvalidated PID file or kill an unrelated process.
- Until ownership/lifecycle is integrated, use only a finite foreground prototype with bounded repeat counts and an explicit cleanup trap. Do not install a daemon or hook it into LuCI preview.

## Acceptance checks

1. Test normal completion, interruption, bad inputs, missing delay helper, failed write and failed delay using mock LED files.
2. On Mi Router 4, compare existing white effects against the prototype: visual color consistency, repeated wave, 10-second baseline and active CPU samples, memory, stop latency and post-stop brightness.
3. Repeat with the AX3000T, then verify service start/stop, effect switching, competing commands, reboot and restoration of standard LED settings.
4. Only then integrate backend selection, diagnostics, optional dependencies, web/LuCI controls and packaging. Maintain existing behavior for users who do not enable the new backend.

## Evidence so far

Shared-loop visual tests worked on Mi Router 4. Two short aggregate CPU samples were 0.13% at idle and 0.73% during the wave; the +0.60 percentage-point difference is preliminary, not isolated worker accounting. Cancellation was confirmed conversationally, without raw readback or latency measurement. The current controller still uses independent kernel triggers.

The tester subsequently confirmed the five finite prototype modes and Ctrl+C cleanup worked as expected on Mi Router 4. Local mock checks passed for normal completion, invalid inputs, missing/failed delay, TERM cleanup and concurrent-instance rejection. AX3000T subsequently completed the four foreground commands without reported errors, and the original service returned to running. See [AX3000T experiment](hardware/ax3000t-sync.md). The tester subsequently confirmed the four effects displayed correctly on AX3000T. The next development gate is explicit worker termination, reap and effect handoff on the spare Mi Router 4 before experimenting with the installed controller. Exact hardware stop latency and full daemon lifecycle remain unverified.

AX3000T follow-up: Breath ran without a reported error; a ten-repeat background run completed with exit 0 and both brightness values 0. Matched ten-second aggregate CPU samples: 0.76% baseline, 1.41% active (+0.65 percentage points). The original service returned to running. This supports low observed system load but is not isolated CPU accounting or a controlled comparison with the shorter Mi Router 4 waveform. Breath-specific visual confirmation and integrated service lifecycle tests remain distinct checks. AX3000T Ctrl+C interruption was subsequently confirmed by the tester.

Existing AX3000T Spooky LED service stop/restoration: PASS, explicitly confirmed by the tester and supported by two inactive/running status cycles. This does not establish lifecycle support for a future integrated daemon.

AX3000T prototype interruption via Ctrl+C: user-reported PASS; raw terminal log and precise stop latency not supplied. Both hardware targets now have user-confirmed interruption tests. This is not a test of the future integrated daemon.

## Service stop/restoration summary

| Target | Service stop | Service restoration | Evidence |
|---|---|---|---|
| Mi Router 4 | PASS | PASS | User clarification; no corresponding service log or version supplied |
| AX3000T | PASS | PASS | Terminal log and user confirmation |

These checks are not a claim that the future integrated Sync Engine service has been tested.

## Finite manager handoff experiment

`experiments/manager-test.sh` runs a fixed five-stage sequence: kernel blue heartbeat, shared white wave, kernel orange fast timer, shared white heartbeat, off. The parent starts and reaps a direct background worker before changing triggers. It shares the finite prototype lock; it is not safe to run alongside the installed controller or unrelated LED managers. Local mock tests passed under Linux sh and BusyBox ash for handoff, TERM cleanup, lock rejection, missing timer and parent/worker delay failures. The tests use mock files and accelerated sleeps, not real GPIO or precise timing. The experiment is not a permanent daemon, auto-selector or production integration. Mi Router 4 physical handoff test: user-reported PASS; no raw output supplied. SIGKILL cannot guarantee cleanup; reset LEDs manually only after checking no experiment is running. Existing controller, configuration and packaging remain unchanged.

## Interactive manager prototype

`experiments/interactive-test.sh` is a foreground BusyBox ash command loop, not an installed daemon or public IPC endpoint. Commands are exact allowlisted strings: `blue heartbeat`, `orange fast`, `white wave`, `white breath`, `white heartbeat`, `white slow`, `white fast`, `off`, `status`, `help`, `quit`. Kernel/Sync is selected by this fixed mapping, not by a general capability-based Auto Engine. Repeating the current effect reports Unchanged without spawning another worker. EOF or a 60-second input timeout exits the manager; the software worker also has a finite repeat bound. Child cleanup clears brightness and the parent stops and reaps the child before handoff. No external PID files or eval. Only the two binary status channels are supported. Run alone with other LED managers stopped. SIGKILL cannot guarantee cleanup; the worker bound is not a substitute for production supervision. Local BusyBox ash mock checks passed for command switching, repeated command, invalid command, status, quit, EOF and TERM cleanup; a second instance was rejected by the mock preflight. Mi Router 4 interactive hardware test: user-reported PASS. Individual command logs, timeout duration verification, exact stop latency and full integration remain unverified. Next development step: capability-based backend selection with explicit override and safe handling of missing triggers or delay helpers. The controller and packaging remain unchanged.

## Capability-based Auto Engine experiment

`experiments/auto-test.sh` caches the two binary status channels' trigger lists at startup and probes the explicit fractional sleep helper. Commands have the form `auto|kernel|sync COLOR EFFECT`, for blue/orange/white and heartbeat/fast/slow/wave/breath; also caps, status, off, quit, help. Auto prefers kernel for supported single-channel effects, Sync otherwise; white always requires Sync in auto mode. Explicit kernel white is permitted only with both required triggers and prints a drift warning. An unavailable request is rejected before changing the active effect. No automatic installation or unloading of modules. Startup requires both channels and none, but not any particular optional trigger or timer helper. A worker-ready marker in the private experiment lock prevents normal handoff before signal handlers are installed. Local BusyBox ash mock tests passed after fixing a rapid-switch startup race: kernel and Sync choice, duplicate effect, override, missing triggers, missing delay helper, rejection without effect change and final cleanup. Tests use regular files, not hardware. Mi Router 4 Auto Engine console sequence: user-reported hardware PASS. Startup failure races, exact stop timing, long-running supervision and integrated service behavior remain to be tested. The prototype is foreground-only, bounded and not integrated into the existing controller. Run alone with other LED managers stopped. No red channel or PWM support. Restart the experiment to refresh capabilities. Do not remove a stale lock until all experiment processes are gone.

## Next integration gate

Prepare an opt-in backend setting while retaining the existing kernel behavior by default. Keep the integrated candidate separate from installed services until mock regression, worker lifecycle and hardware tests pass. Verify the monitoring loop remains responsive, prior workers are stopped before changes, missing helpers produce a clear failure, and old configurations remain usable. Do not bump the release or deploy automatically.

## Integrated controller candidate (experimental)

`experiments/controller-test.sh` is a separate copy of the 0.7.0 controller with an opt-in ENGINE=kernel|sync|auto setting. Production files, package and LuCI remain unchanged. The included test configuration defaults to standalone, kernel, polling every two seconds. Use a separate config and event file; `show` is deliberately disabled in this candidate because a software preview cannot outlive its owner. `run` is limited to 60 polling iterations by default (not a hard wall-clock timeout). A single cooperative worker checks a private stop marker between writes and at most 500 ms of each requested delay; the parent waits for exit before handing off LED ownership. This does not guarantee stop latency if a helper or sysfs hangs, and SIGKILL/power loss is not fully handled. Stop all other LED managers before running; do not remove a stale lock until all experiment processes are gone. Only binary pairs support Sync; network activity triggers remain native in Auto. Kernel default needs no GNU sleep. Missing mixed-color Sync capability fails closed (off) instead of pretending the color is synchronized. Candidate CI checks are added; their results and physical tests are pending at creation. Do not install or enable this experimental copy as a service.

### Integrated candidate CI gate

GitHub Actions run [46981090037](https://github.com/Farmilarington/Spooky-LED/actions/runs/46981090037), revision `c7a9dd39d260c2d0dbbead5f20aae8ebc270ae31d7877e2c6dbbed778dc87748`, completed successfully. All existing regression steps and the new integrated candidate test passed. The candidate test covers monitor/event switching, a second owner rejection, worker shutdown, post-stop brightness and missing-delay behavior on mock files. The controller source is unchanged from `482a3018d5631b9fd91e8420aa9fca13e15bcdabf9a01ec501fcbb7bf4ec0905`. Next hardware gate: standalone normal → update (white slow) → internet (orange fast) → normal, then TERM and brightness readback. This is not a real ZMS outage or update, and the installed service remains unchanged.

### Integrated runtime hardware gate — PASS

Mi Router 4: tester reported success for the standalone normal → simulated update → simulated internet → normal sequence and requested shutdown check. No individual terminal logs or timing measurements were provided. See [Mi Router 4 hardware report](hardware/mi-router-4.md). Next physical gate: repeat the bounded candidate on AX3000T, first with standalone events, then separately with real ZMS monitoring if available; keep installed controller/configuration unchanged. Production supervision and installation tests remain pending.

### AX3000T integrated standalone gate — PASS

Terminal log confirms all 12 diagnostic profiles OK, automatic Kernel → Sync → Kernel → normal event switching, TERM/wait completion, both LED brightness values zero and original service restored to running. See [AX3000T hardware report](hardware/ax3000t-sync.md). Both physical targets have now passed the isolated integrated standalone sequence (Mi Router 4 user-reported, AX3000T log-supported). Live ZMS monitoring, production procd lifecycle, long-running supervision and exact stop latency remain pending. Next test uses the separate candidate configuration in zms mode without altering Zapret Manager, VPN or installed controller settings.

### Live ZMS hardware gate — user-reported PASS

AX3000T bounded live ZMS trial was confirmed successful by the tester. Individual state/transition logs were not supplied; actual TESTING/ERROR/UNKNOWN transitions remain unverified. Next gate: isolated procd supervision experiment on the spare Mi Router 4, with distinct configuration, bounded runtime, explicit start/stop and no automatic replacement of the production service. Keep 0.7.0 unchanged until lifecycle and regression checks pass.

## Temporary procd lifecycle experiment

`experiments/spooky-next-test` is an rc.common/procd script intended to be downloaded directly to `/tmp/spooky-next/spooky-next-test`, not `/etc/init.d`. It uses the unchanged integrated controller revision 482a301, separate `controller-procd.conf` (standalone, auto, two-second polling), and `/tmp/spooky-next/procd.event`. It uses the shared experiment lock to exclude other candidate owners and checks whether the installed LED service is running. Stop all competing LED managers manually. No enable, boot registration or automatic respawn; 120 polling iterations maximum. Uses procd TERM timeout 10 seconds and waits up to 12 seconds after stop for the controller lock to disappear; a remaining lock is a failure, never an invitation to delete it. Restart relies on rc.common stop/start and the lock guard. Do not start the installed controller while the candidate is active or its cleanup is uncertain. This is a bounded lifecycle trial, not an installed production daemon; crash recovery, long-running supervision and actual procd behavior are not verified. Mock wrapper tests and syntax added to CI, results pending at creation. Source reference: OpenWrt v25.12.5 rc.common (https://raw.githubusercontent.com/openwrt/openwrt/v25.12.5/package/base-files/files/etc/rc.common), specifically start/stop hooks and service status.

### procd trial result

CI 46986720897 passed, including integrated controller and wrapper mock checks. Actual Mi Router 4 startup on wrapper revision 734fc13 failed: two attempts returned `not running`. Diagnosis pending; no hardware lifecycle pass claimed. The installed controller remains unchanged.

Procd trace update: failure occurs in the initial LED reset, specifically both builtin printf trigger writes; no Sync worker was started. A dedicated write probe was added to compare builtin and external commands and process context. Do not treat this as a fixed bug until hardware results are available.

### Procd write workaround

Mi Router 4 comparison probe established builtin printf returns 1 for both LED trigger writes only under procd; echo and external BusyBox printf succeeded in both contexts. UID, effective capabilities, seccomp and sysfs mount mode matched. The experimental controller now routes every sysfs write through `led_write`, using echo for ordinary values and external BusyBox printf for literal-sensitive strings. Log output is best effort and event-file writes use echo for validated fields. Mock regression injects failure for former builtin LED printf formats. This is a compatibility workaround, not a confirmed internal root cause; CI and hardware retest are pending. No changes to production controller or packages.

### Corrected bounded procd lifecycle gate — PASS

Mi Router 4 terminal output confirms start running, restart running, stop inactive, lock removed and both LED brightness values zero using the corrected candidate 55cda02 and original temporary wrapper. Update event was submitted before restart, but actual worker activity at restart is not independently logged. CI [46990601848](https://github.com/Farmilarington/Spooky-LED/actions/runs/46990601848) passed, including candidate and wrapper regression checks. This is a bounded service experiment, not full production daemon certification. Preserve production 0.7.0. Next development stage: optional third status LED and a hardware-aware palette, isolated from the existing two-channel configuration and with explicit compatibility tests. Long-running lifecycle and production installation remain future gates.

## Multi-channel palette preview

`experiments/palette-test.sh 3 palette 1` previews seven lit binary combinations and off on Mi Router 4; masks are ordered blue/yellow/red. Names blue=100, orange=010, red=001, white=110, pink=101, fire=011, rose=111, off=000. Names are approximate subjective labels; pink and rose may look similar. `chase` steps through masks more quickly, `heartbeat` pulses a mixed mask, and individual color names hold for two seconds per repeat. `2` mode supports blue/orange/white/off and skips the red channel entirely, even if present; requesting a red-containing color fails before writes. Explicitly select 2 or 3; no automatic use of radio LEDs. Binary max_brightness=1, none trigger and fractional sleep helper required. Shared experimental lock, checks known running services, bounded repeats 1..10, echo-based sysfs writes and EXIT cleanup for normal and catchable termination. Stop all competing LED managers manually; no atomic multi-channel writes, crash guarantee, PWM, or stock trigger restoration. This isolated preview does not change installed files or integrate red into the controller, events or procd. New CI mock checks verify actual brightness masks, absent/untouched red in two-channel mode, lock guard, invalid input and TERM cleanup. CI and hardware test pending at creation.

### Multi-channel preview gate — PASS

Mi Router 4 tester confirmed visual preview and corrected brightness readback. CI 46991638255 passed, including mask sequencing, two-channel compatibility and TERM cleanup mocks. Initial CI failure was corrected in the test helper path only. Next development stage: integrate optional RED_LED and named masks into the candidate controller, retaining default two-channel behavior and explicit rejection of unavailable red-containing colors; no production changes yet.

## Optional third channel in integrated candidate

The experimental controller accepts RED_LED (empty by default). Explicitly enabled third-channel mode requires three distinct binary LED channels and the none trigger on red. Masks blue/yellow/red: blue 100, orange 010, red 001, white 110, pink 101, fire 011, rose 111, off 000. Auto selects native single-channel effects when available and shared Sync for multi-channel timed effects; explicit Kernel remains independent trigger control, not phase aligned. Steady/off use direct writes. Legacy alternate remains blue/yellow only; red-containing alternate is rejected. Red-containing colors are unavailable without explicit RED_LED, and disabled red is never written. All selected channels reset on cleanup. No production config/package/LuCI changes. Mock test exercises red/pink/fire/rose profiles and pair isolation; CI and physical retest pending. Colors are subjective, not calibrated RGB; no PWM, atomic writes or multi-color chase integration yet.

### Integrated red channel hardware gate — PASS

Mi Router 4 tester reported success for the optional RED_LED controller and requested mixed-color event/cleanup sequence. No raw terminal log supplied. CI [46993394426](https://github.com/Farmilarington/Spooky-LED/actions/runs/46993394426) passed all checks, including optional red and legacy pair isolation. Next gate: verify the same controller revision on AX3000T with the existing configuration and RED_LED unset; then prepare hardware-aware configuration/UI integration. Production 0.7.0 remains unchanged. Three-channel procd restart and long-running supervision are still pending.

### Optional-red candidate pair regression — PASS

AX3000T tester reported success for the standalone two-channel regression sequence on candidate 384cdc1, after the Mi Router 4 optional-red trial. Individual logs were not supplied. Both hardware configurations now have user-confirmed runtime trials, supported by passing mock CI. Next stage: design a hardware-aware configuration schema and preview/UI changes without replacing production 0.7.0. Production integration, three-channel procd lifecycle, long-running supervision and package install/upgrade tests remain pending.

## Next Lab configurator (experimental)

`docs/next.html` is a separate Russian-language, self-contained offline UI for candidate 384cdc1; stable 0.7.0 configurator unchanged. It exports all 58 candidate settings from the candidate defaults, validates named channels and color/effect compatibility, preserves existing settings when hardware changes (reports invalid profiles instead of silently rewriting them), shows approximate paused-by-default preview and offers six legacy-style presets plus Crimson Ghost for three channels. Sync excludes native-only traffic triggers; actual trigger availability and binary status must be checked on the router. No shell config import, preset JSON interchange or LuCI integration yet. Mock schema tests check defaults, incompatible colors/effects, malformed channels, preset isolation and ash export syntax; real browser testing remains pending. Candidate still finite, not production release.

## Next Lab LuCI draft

Web Next Lab CI [47224273371](https://github.com/Farmilarington/Spooky-LED/actions/runs/47224273371) passed. The separate `experiments/luci-next/` add-on uses the exact same 58-setting JS schema and presets, a native LuCI view, paused animation preview, all profiles, and an inventory-only RPC object `spooky-next`. Its ACL grants only inventory read; no service, preview-hardware, save or write methods. Export is a local draft, never an applied configuration. Installer refuses existing destination files, checks prerequisites, restarts rpcd and leaves production files untouched; uninstall removes only the named experimental files. Installation may temporarily interrupt LuCI RPC and require sign-in. English UI for this first draft; real browser, real RPC, installer and uninstall tests pending. Added mocked UI and schema/ACL checks to CI. Do not install on production until tested on spare device.

### Next Lab LuCI draft hardware gate — PASS

Mi Router 4 installation log and explicit 7/7 UI checklist received for revision e440eb1, with passing CI 47228552090. The read-only inventory, palette, engine selection, Crimson Ghost, preview and local config generation worked according to tester. Next gate: separate persisted experimental configuration with strict server-side validation and no service control; only after that, bounded candidate lifecycle. Preserve production files and service. Direct codeload archive worked where github.com timed out; root cause of timeout unknown.

## Next Lab persisted draft

Separate /etc/spooky-next.conf and .bak files; get/save/restore RPC with revision conflict detection, fixed schema, literal-only parsing, channel checks, cross-field checks, root-only permissions, serialized writes and same-directory atomic config replacement. Save backs up previous version (defaults on first save); restore swaps current and backup. No service control or application of settings. Backup replacement and config replacement are two separate operations, not a single transaction; interrupted write may alter backup while leaving current unchanged. Stale lock requires manual inspection. Existing 0.7.0 files untouched. UI reads persisted draft, save, restore and discard. For update uninstall prior experimental add-on first using old uninstaller, then install new revision; persisted draft retained by new uninstaller. Mock UI and server schema tests added, real RPC persistence and failure paths pending.
