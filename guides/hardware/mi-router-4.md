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

Next: take matched idle and active 10-second aggregate /proc/stat measurements, confirm the worker is alive during the active sample, test cancellation/cleanup, and assess optional timing dependencies before changing the controller. A missing or failed delay helper must not result in a tight loop.

Installation and automatic service tests remain pending. Avoid treating the radio LED entries as extra front-panel channels.
