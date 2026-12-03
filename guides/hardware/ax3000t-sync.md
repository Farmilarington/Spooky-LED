# Xiaomi Mi Router AX3000T — Sync Engine experiment

Device test, 2026-12-02.

| Item | Observed value |
|---|---|
| Model | Xiaomi Mi Router AX3000T |
| Board | xiaomi,mi-router-ax3000t |
| Target | mediatek/filogic |
| System | ARMv8 Processor rev 4 |
| Firmware | OpenWrt 25.12.5 r33051-f5dae5ece4 |
| Kernel | 6.12.94 |
| Root filesystem | squashfs |
| blue:status maximum brightness | 1 |
| yellow:status maximum brightness | 1 |

Tested isolated prototype revision `b4d468894920d209b11cf82224569cdf7e4ec64e58d1f73f04c1bd8ed30d2fec`.

- Existing Spooky LED service initially reported running.
- The explicit GNU sleep executable accepted a 0.1-second delay without a reported error.
- Downloaded the prototype (2063 bytes) into /tmp.
- Stopped the existing service and confirmed inactive.
- Ran wave (5 repetitions), heartbeat (5), slow (5), fast (10). All commands returned to the prompt with no reported errors. The tester subsequently confirmed that the displayed effects looked correct on AX3000T, in response to a specific question about unintended orange/blue flashes. Numeric exit codes and elapsed time were not provided.
- Restarted existing Spooky LED service and confirmed running.

This demonstrates a successful foreground prototype test on a second target, including user-reported visual synchronization for the four tested modes. Precise timing and actual restored LED appearance after service restart on this target remain unconfirmed. Ctrl+C interruption was subsequently confirmed by the tester. See the follow-up CPU measurements below. No changes to the installed controller, its configuration, or autostart were requested or shown. The prototype was not installed as a service.

## Follow-up Breath and CPU test

With the original controller confirmed inactive, the same finite prototype ran `breath 5` without a reported error, then `breath 10` in the background. Two 10-second aggregate `/proc/stat` samples (busy excluding idle and iowait) gave 0.76% at baseline and 1.41% with the animation, a difference of +0.65 percentage points. The worker passed `kill -0` after the active sample, completed with exit status 0, and both selected brightness attributes read 0. The original controller was restarted and status returned to running. Visual appearance of Breath specifically was not separately described in the submitted follow-up. These short system-wide samples are not isolated worker CPU accounting. The Mi Router 4 measurement used a shorter waveform, so the two results are not a controlled cross-platform benchmark. No raw cancellation log or memory benchmark on AX3000T was supplied.

## Service stop and restoration — PASS

The tester explicitly confirmed the existing Spooky LED service stop and restoration checks. The submitted terminal log shows two complete stop/start cycles: `stop` followed by `status` = `inactive`, and `start` followed by `status` = `running`. This is a pass for the existing service lifecycle during the isolated prototype experiment, not a test of a future integrated Sync Engine daemon. Interruption of the prototype via Ctrl+C on AX3000T: PASS, explicitly confirmed by the tester without submitting the terminal log. Exact stop latency and separate post-interruption brightness readback were not supplied.

## Integrated controller candidate — standalone hardware PASS

On AX3000T / OpenWrt 25.12.5, the tester downloaded controller and configuration from revision `482a3018d5631b9fd91e8420aa9fca13e15bcdabf9a01ec501fcbb7bf4ec0905` (26306 and 2851 bytes respectively). Set ENGINE=auto, MONITOR_MODE=standalone. Startup check returned to the prompt without errors; doctor reported Sync available and all 12 profiles OK. Both status channels have max brightness 1. Doctor selected Kernel for NORMAL, ERROR, UNKNOWN, SSH, INTERNET, CPU, SECURITY, DEVICE; Sync for TESTING, STRATEGY, THERMAL, UPDATE. These are capability checks, not physical execution of all profiles.

The existing service was running and confirmed inactive after stop. The bounded candidate logged the following complete sequence:

```text
backend=kernel color=off effect=off
backend=kernel color=blue effect=heartbeat
mode=normal
backend=sync color=white effect=slow
mode=update
backend=kernel color=orange effect=fast
mode=internet
backend=kernel color=blue effect=heartbeat
mode=normal
```

TERM followed by wait returned to the shell with a Done job notification; both brightness attributes read 0. The installed service was restarted and status returned running. No explicit exit code, separate visual report, stop latency, or independent worker process inventory was supplied. This is a log-supported pass of standalone event handoff and cleanup on AX3000T, not an actual update/outage or live ZMS integration test. The installed controller was not replaced.

## Live ZMS monitoring — user-reported PASS

The tester confirmed that the bounded five-poll live ZMS trial on AX3000T worked, using the existing integrated controller candidate revision `482a3018d5631b9fd91e8420aa9fca13e15bcdabf9a01ec501fcbb7bf4ec0905` with a separate configuration in zms mode. Record a general user-reported pass of the requested diagnostic, live monitoring, shutdown and restoration sequence. No raw state output or logs were supplied for this trial, so specific observed ZMS states, transitions, poll duration and exit code cannot be independently established. In particular, do not claim that actual TESTING, ERROR or UNKNOWN transitions occurred. No intentional VPN or Zapret changes were requested. Installed service replacement and procd supervision are not tested by this experiment.

## Optional-red controller: legacy pair hardware regression — user-reported PASS

The tester confirmed the requested AX3000T standalone regression trial of revision `384cdc129af0fbe99fc67e541fb8d20ed23ad92d15ba552447eb781458d4e322` worked well using the existing two-channel configuration without RED_LED. The requested sequence was check/doctor, installed service stop, normal → simulated update → simulated internet → normal, TERM, two-channel brightness readback and original service restoration. No individual terminal output, brightness values or exit code were supplied for this trial; record a general user-reported pass rather than independent verification of each assertion. CI [46993394426](https://github.com/Farmilarington/Spooky-LED/actions/runs/46993394426) had already passed the optional-red and pair regression mocks. No installed controller replacement or ZMS/network changes were requested.
