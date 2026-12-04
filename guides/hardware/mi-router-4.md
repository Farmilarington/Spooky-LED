# Xiaomi Mi Router 4 — hardware observations

Community hands-on development test, reported 2026-12-02. Subjective visible colors, not instrumented measurements. This is **not** a package installation or full compatibility test.

## Device and software

| Field | Observed value |
|---|---|
| Model | Xiaomi Mi Router 4 |
| Board | `xiaomi,mi-router-4` |
| SoC | MediaTek MT7621 ver:1 eco:3 |
| Hardware revision | Not recorded |
| Target | ramips/mt7621 |
| Firmware | OpenWrt 25.12.6, r33311-981c978eff |
| Kernel | 6.12.112 |
| Package manager | apk |
| Reported memory total | 118736 KiB (115.95 MiB) |
| Reported available memory | 49084 KiB |
| Available overlay | 91.9 MiB |

## LED inventory

- `blue:status`, `yellow:status`, `red:status`: max_brightness=1, initial trigger [none].
- `mt76-phy0`, `mt76-phy1`: max_brightness=255; radio-associated, not selected for physical status tests.
- All three status LEDs list none, timer, heartbeat, default-on, netdev, Ethernet port link/speed and phy0/phy1 rx, tx, assoc, radio, tpt triggers.
- **pattern was absent on the initial firmware configuration.** After installing the matching `kmod-ledtrig-pattern-6.12.112-r1` from the official repository, the user confirmed the manual pattern test worked on `blue:status`.

## Manual color combinations

Order: blue / yellow / red. Sequential brightness writes (0 or 1) while trigger=none. The test ended with all three channels off. Colors are subjective descriptions, not RGB measurements.

| B/Y/R | Reported appearance |
|---|---|
| 000 | Off |
| 100 | Blue |
| 010 | Orange |
| 001 | Bright red |
| 110 | Bright white |
| 101 | Pinkish white |
| 011 | Bright orange-red |
| 111 | Pinkish white, slightly dimmer |

The yellow-named channel appears orange, as on the AX3000T. Blue + red was reported visually similar to the all-on state, so seven distinct lit colors are **not** established. The slightly dimmer all-on appearance is an observation, not proof of an electrical cause.

## Test status

- Physical LED inventory and manual combinations: observed.
- Physical `heartbeat` and `timer` on `blue:status`: passed by visual observation (timer configured with 200 ms on and 200 ms off). Actual timing was not instrumentally measured. The test ended with trigger `none` and brightness 0.
- Physical `pattern` on `blue:status`: user confirmed successful visual test after module installation; test sequence `1 150 0 150 1 150 0 1000`. Exact timing and other channels not measured. Initial APK HTTPS failures resolved before installation; cause unknown. Repository refresh and matching module availability were observed in terminal output; installation success reported by user.
- `netdev`, Wi-Fi triggers and timer/heartbeat on other channels: not tested yet.
- Spooky LED 0.7.0 installation, first start, LuCI, reboot, removal, ZMS, detectors: not tested.
- Third channel support is not implemented in the current two-channel controller.
- No changes to firmware or installed packages were needed for the initial color test; the subsequent pattern test required the additional kernel module.

## Temporary controller test

Source revision `11c76bfb4a090d81d610286840a0b3b0c33d8718b3a57f478f42df16b2a9b819`, downloaded to `/tmp/spooky-test`, standalone mode, blue/yellow channels. Shell syntax checks passed; `doctor` reported all 12 configured profiles OK. This checks trigger availability, not color accuracy.

Manual `show` tests: user reported heartbeat, triple, alternate, morse, custom and off worked satisfactorily; white breath and white wave showed unwanted orange. No package or service installed during these tests. The controller starts the two kernel patterns sequentially, so phase mismatch is a plausible explanation; not yet confirmed. Both binary channels are required simultaneously to produce white. Follow-up: white slow showed orange near the end of the on interval; white heartbeat showed orange between pulses. White steady was requested but no explicit result was reported.

## Shared-loop control experiment

After disabling the controller's effects, both channels were driven directly by one shell loop: blue on, yellow on, sleep 1 s, blue off, yellow off, sleep 1 s, repeated five times. The user reported that the unwanted orange flashes disappeared. This supports a phase mismatch between independent kernel trigger animations as a likely cause. It does not demonstrate atomic switching or prove the cause instrumentally. Shorter wave timings, CPU overhead, cancellation and ownership of the LEDs still need testing before implementing a shared scheduler.

## Subsecond timing experiment

The installed BusyBox `sleep` rejected fractional seconds (`invalid number`), and `usleep` was not present. The finite loop therefore initially completed without the intended delays; that run is not a successful animation test. After adding `coreutils-sleep` from the official package repository, the user confirmed the test using `/usr/libexec/sleep-coreutils` worked. The shared-loop sequence used 100/200/200/200/400/600 ms (on/off/on/off/on/off), repeated five times, with command failures short-circuiting the loop. This is a user-reported visual pass, not an instrumented timing or CPU measurement. No persistent Spooky LED service was installed.

## Preliminary performance observation

A background test was launched for 30 repetitions of the shared 1.7-second waveform. Three subsequent BusyBox top snapshots reported aggregate CPU idle of 97%, 99%, and 99%, and load averages 0.00 / 0.00 / 0.02. Reported free memory was 51936, 51872, and 55156 KiB. The shell later reported the finite job Done. The baseline header is missing from the submitted output, and the animation process is not identifiable in the snapshots; therefore these figures are preliminary and cannot establish incremental CPU or RAM overhead. Raw process arguments and identifiers are intentionally omitted.

## Matched short CPU samples

On the same Mi Router 4 / OpenWrt 25.12.6, the tester sampled aggregate `/proc/stat` counters over 10 seconds with both status LEDs off, then over 10 seconds while a finite shared-loop wave ran (100/200/200/200/400/600 ms, using `/usr/libexec/sleep-coreutils`). CPU busy excluding idle and iowait was 0.13% at baseline and 0.73% during the wave, a difference of +0.60 percentage points across the four logical CPUs. The worker passed `kill -0` after the active measurement and subsequently completed normally. These are two short system-wide samples, not isolated worker CPU accounting, repeated benchmarks, worst-case load or a RAM overhead measurement. No persistent service was installed.

## Cancellation experiment

A finite worker was launched with a TERM/INT trap that writes zero to both brightness attributes. The tester was asked to send TERM, wait for the worker and check both brightness attributes for zero. The tester replied affirmatively; raw cancellation output, actual stop latency and exact readback were not supplied. Treat this as a user-reported pass, not an instrumented cancellation guarantee.

## Isolated Sync Engine prototype

Prototype revision `b4d468894920d209b11cf82224569cdf7e4ec64e58d1f73f04c1bd8ed30d2fec`, `experiments/sync-test.sh`. The tester confirmed all five requested foreground modes (wave, breath, heartbeat, slow, fast) and the Ctrl+C cleanup/readback test worked as expected. This is a conversational hardware confirmation; raw brightness readback, precise stop latency and long-term stability were not supplied. The finite prototype was not installed as a service.

The prototype and its mock test were reproduced and executed in a local Linux shell: normal completion, invalid repeat counts, unsupported effect, failed delay and missing delay helper passed. A separate mock TERM and concurrent-instance lock test also passed. Mock files do not model hardware timing or the OpenWrt service lifecycle.

## Service stop and restoration — user-reported PASS

Following the two-device test summary, the tester clarified that service stop and restoration were checked and should both be marked passed. Record the Mi Router 4 checks as user-reported PASS; the submitted Mi Router 4 logs do not identify the service version or show its stop/start commands. Earlier statements about the finite prototype not being installed as a service refer to that isolated experiment. Full installation, reboot and integrated Sync Engine daemon tests remain pending.

The existing controller and release version remain frozen. Avoid treating the radio LED entries as extra front-panel channels.

## Finite manager handoff — PASS

Revision `73efad3da4784a13818034c6e1f475243856528cc4ad6b1a3b529a16079e8fdd`: the tester reported that the five-stage Kernel/Sync handoff experiment worked correctly on Mi Router 4. Raw exit code, brightness readback, and separate interruption log were not submitted for this revision. Record the result as a user-reported hardware pass. The production controller remains unchanged.

## Interactive manager — user-reported PASS

Revision `a18557f4fd17962956c6a349324e20a451edc2fbdd4e56f379234fae8a886b87`: the tester confirmed that the interactive foreground manager worked well following the command-switching test instructions, including the requested repeated-effect check. This is a general user-reported hardware pass; no individual command output, PID comparison, measured stop latency, or independent timeout test was supplied. The production controller remains unchanged.

## Capability-based Auto Engine — user-reported PASS

Revision `a422d6db2c808901419e10f5a39552ddd21522067accdf07f3432942b9ec9c66`: the tester confirmed the requested Auto Engine console sequence worked as expected on Mi Router 4, including automatic and explicit backend selection, repeated commands and shutdown. Individual terminal output and timing measurements were not supplied. Missing-capability scenarios remain mock tests rather than physical module-removal tests. This is a pass of the isolated prototype, not the integrated controller.

## Integrated controller candidate — diagnostic pass

The tester confirmed the isolated candidate's syntax/check/doctor preparation on Mi Router 4 (revision `e303fef3c43a2376b724249ec30cc29df8124623aebab02aa4c2650a6c305c74`). Individual diagnostic output was not supplied. The first CI run passed the existing regression suite but failed the new worker test; the published owner assignment had lost one dollar sign, so the worker could not check its parent PID. Corrected the assignment and added a regression assertion. Integrated event switching and worker lifecycle on physical hardware remain pending.

The tester subsequently confirmed the corrected `OWNER` assignment on Mi Router 4 (controller revision `482a3018d5631b9fd91e8420aa9fca13e15bcdabf9a01ec501fcbb7bf4ec0905`). The second CI run stopped at the newly added assertion because its literal PID assignment check also lost a dollar sign. The assertion was corrected without changing the candidate controller. This confirmation is a source inspection, not a runtime test.

## Integrated controller candidate — event handoff PASS

The tester confirmed the requested standalone runtime sequence on Mi Router 4 using controller revision `482a3018d5631b9fd91e8420aa9fca13e15bcdabf9a01ec501fcbb7bf4ec0905`: normal blue heartbeat (Kernel), simulated update event (white slow, Sync), simulated internet event (orange fast, Kernel), clear-event returning to normal, and the requested TERM/cleanup check. Recorded as a user-reported pass of the test sequence, without individual raw logs, measured latency or independently recorded brightness values. This does not establish real ZMS status switching, an actual outage or firmware update, or installed procd service lifecycle. The corresponding mock CI run 46981090037 passed. Production 0.7.0 remains unchanged.

## Temporary procd lifecycle trial — startup FAIL, diagnosis pending

Wrapper revision `734fc134762c699cff24420400291246c775f3753911ec1939294c06f18f0776`, Mi Router 4 / OpenWrt 25.12.6. Download and shell syntax check completed without reported errors. Two start attempts returned to the prompt, followed by `status` reporting `not running` each time. Do not mark service start, restart, stop or cleanup as passed for this revision. CI run [46986720897](https://github.com/Farmilarington/Spooky-LED/actions/runs/46986720897) passed, including wrapper mocks; those mocks do not execute the actual rc.common/procd process lifecycle. Request service info, relevant syslog and lock/process inventory before changing the implementation. Root password warning is still present in the supplied login banner.

Follow-up diagnostics: procd `info` shows instance1 registered with `running: false`, `exit_code: 1`, command `/bin/sh /tmp/spooky-next/controller-test.sh run`, TERM timeout 10 and the four expected environment variables, including `SPOOKY_TEST_POLLS=120`. The experiment lock is absent and the process inventory showed no controller-test.sh process. Configuration reports standalone, auto, two-second polling. Filtered syslog shows only the earlier successful manual integration test, with no identifiable new controller-mode entries. Root cause is not yet established. Next diagnostic: temporarily redirect a shell trace of the actual procd-launched process to a private file, then restore the original wrapper; do not mark lifecycle success or modify production files.

Procd-launched shell trace narrows the failure to the initial `kernel_apply off off`: both `reset_led` calls return failure at `printf 'none\n' > .../trigger`, before the subsequent brightness write. The trigger lists were readable and contain `none`, the lock was acquired and removed by cleanup, and no Sync worker was started. The trace does not show the underlying errno. The original wrapper was restored after the trace. `experiments/procd-write-probe.sh` compares shell builtin printf, echo and external BusyBox printf, permissions and process context under SSH versus procd. It only targets the two previously tested binary status channels, writes none/zero and requires exclusive ownership. The actual reason for failed writes remains unconfirmed.

### Procd write comparison — failure isolated

The tester ran `procd-write-probe.sh` under SSH and procd. On both blue and yellow status channels, all four write methods succeeded under SSH. Under procd, builtin printf returned 1, but builtin echo, external BusyBox printf and brightness echo returned 0. Both contexts reported uid/gid 0, identical effective capabilities, NoNewPrivs 0, Seccomp 0, normal PATH and writable sysfs. This establishes the observed builtin printf-specific failure, not its internal BusyBox/kernel cause. The probe completed, its lock was released and the original wrapper restored. The candidate now uses a shared LED write helper with echo for ordinary values and external BusyBox printf for values needing literal preservation. Log output is best effort; event-file writes also avoid builtin printf. Added a mock regression simulating failed builtin LED printf formats. CI and physical procd retest pending. Production controller unchanged.

## Temporary procd lifecycle — corrected candidate PASS

Controller revision `55cda02e70af345794c3b5af432076e4df1c6c0b25a19273e964180ec28fde26`, original wrapper revision `734fc134762c699cff24420400291246c775f3753911ec1939294c06f18f0776`, Mi Router 4 / OpenWrt 25.12.6. Updated candidate downloaded (26544 bytes), shell syntax check succeeded and file replaced. Start followed by a three-second delay returned running. Tester submitted `event update 45` using the dedicated procd event file, then restart reported Experiment lock released, and status after three seconds was running. Stop reported Experiment lock released, status inactive, explicit lock check LOCK OK, and both blue and yellow brightness values 0. This establishes bounded procd start/restart/stop and lock/brightness cleanup on real hardware after the write workaround. The submitted terminal log does not include mode/worker log lines or explicit visual confirmation that Sync was active at the moment of restart; do not claim independent proof of restart during Sync. CI [46990601848](https://github.com/Farmilarington/Spooky-LED/actions/runs/46990601848) completed successfully, including integrated controller regression and wrapper mock tests. Production daemon, auto-respawn, boot registration, crash recovery and long-running supervision remain untested. No production service or configuration was replaced.

## Multi-channel palette preview — user-reported visual PASS

Tester reported the isolated three-channel prototype worked perfectly on Mi Router 4 (script revision `33d30bcd3c3510f5d661c9e95f9fb06b1cd4eaa8711ed5a886b1b146c6794cfb`). The submitted terminal output shows the final brightness-read command failed because this BusyBox ash did not expand the Bash-style brace expression. This does not indicate a controller failure, but final brightness readback remains pending. Use `for c in blue yellow red; do echo "$c: $(cat /sys/class/leds/$c:status/brightness)"; done` instead. No individual animation timing or mask logs were submitted. Production remains unchanged.

The tester subsequently confirmed the corrected ash-compatible brightness check was good (user-reported, no individual raw brightness values supplied). The standalone palette preview and its normal cleanup are therefore recorded as user-confirmed PASS. CI run [46991638255](https://github.com/Farmilarington/Spooky-LED/actions/runs/46991638255) on revision `31923a9368e3a1bd12699515627f75c65a2a0b3f319151ff798aed7048de5fa9` completed successfully after fixing the mock's external no-delay helper path; the prototype itself was unchanged. Two-channel compatibility and TERM cleanup have mock coverage; physical third-channel cancellation and two-channel regression retest have not been independently documented.

## Integrated optional red channel — user-reported PASS

The tester confirmed the requested Mi Router 4 trial of controller revision `384cdc129af0fbe99fc67e541fb8d20ed23ad92d15ba552447eb781458d4e322` was good. The requested sequence used a separate configuration with RED_LED=red:status and UPDATE_COLOR=rose, SSH_COLOR=pink, DEVICE_COLOR=fire, checking the candidate diagnostics, event switching, TERM and three-channel brightness readback. Individual terminal logs, exact masks and exit codes were not supplied; this is a general user-reported pass, not an independently measured result. CI run [46993394426](https://github.com/Farmilarington/Spooky-LED/actions/runs/46993394426) completed successfully, including the new optional red controller test and existing two-channel, palette and procd regression tests. Physical two-channel regression on AX3000T with this revision remains pending. Installed production controller unchanged.

## Next Lab LuCI draft — installation and UI PASS

On Mi Router 4 / OpenWrt 25.12.6, the source archive for `e440eb12d059ef5516f71fcf26ad12b65675cd9a99d7b3d259cb8dbadeda66bb` downloaded via `codeload.github.com` (167792 bytes) after HTTPS connection timeouts on github.com. Extraction and experimental installer completed successfully, as shown in the terminal output. Tester explicitly confirmed all seven UI checks: page opens without errors, physical LEDs displayed, 4/8-color palette switch, Kernel/Auto/Sync selection, Crimson Ghost preset, animated preview and configuration generation. Separate raw ubus output and exported configuration were not supplied; inventory display is user-confirmed. CI [47228552090](https://github.com/Farmilarington/Spooky-LED/actions/runs/47228552090) completed successfully. RPC write methods and service control do not exist in this tested revision; uninstall, production coexistence on AX3000T and long-running supervision are not yet tested. No network configuration changes were needed for the successful alternate archive download; the original timeout cause remains unknown.
