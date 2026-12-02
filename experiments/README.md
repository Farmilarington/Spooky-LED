# Experimental synchronized LED test

Not installed, packaged or called by Spooky LED 0.7.0. Use only on the tested Mi Router 4 or another device after confirming both named status LEDs are binary and that no other process is controlling them. Requires a working /usr/libexec/sleep-coreutils. No automatic dependency installation. Foreground only, finite repeats (1–60); effects wave, breath, heartbeat, slow, fast. Run `sh sync-test.sh wave 5`; Ctrl+C requests stop. Both selected LEDs are cleared on normal exit or handled signal; triggers remain none. SIGKILL or power loss cannot execute cleanup. If a stale /tmp/spooky-sync-test.lock exists, remove it only after confirming the prototype is no longer running. Do not run alongside Spooky LED or another LED manager. Environment overrides are for mock tests only. Not a complete lifecycle manager; no third channel or background service yet.

Mock test: `sh tests/sync-prototype.test.sh`. Mi Router 4: all five finite modes and Ctrl+C cleanup reported working by the tester. AX3000T: four foreground modes completed without reported errors and displayed correctly according to the tester; existing service restored to running. Exact latency, repeated effect handoff and daemon integration remain pending.

AX3000T follow-up: Breath completed (exit 0 on ten-repeat run), both brightness values returned to zero, and original service restarted. Ten-second CPU samples: 0.76% idle / 1.41% active (+0.65 percentage points). See [hardware report](../guides/hardware/ax3000t-sync.md) for limitations.

Existing AX3000T service stop and restoration: PASS (two inactive/running cycles in the terminal log, explicitly confirmed by the tester). Integrated Sync Engine service lifecycle remains pending.

AX3000T Ctrl+C interruption: PASS, explicitly confirmed by the tester without raw terminal output. Exact stop latency and integrated daemon lifecycle remain pending.

Service stop and restoration: PASS on both hardware targets per tester clarification; AX3000T has accompanying terminal output, Mi Router 4 is user-reported. Integrated daemon tests remain pending.

## Finite manager handoff experiment

`experiments/manager-test.sh` runs a fixed five-stage sequence: kernel blue heartbeat, shared white wave, kernel orange fast timer, shared white heartbeat, off. The parent starts and reaps a direct background worker before changing triggers. It shares the finite prototype lock; it is not safe to run alongside the installed controller or unrelated LED managers. Local mock tests passed under Linux sh and BusyBox ash for handoff, TERM cleanup, lock rejection, missing timer and parent/worker delay failures. The tests use mock files and accelerated sleeps, not real GPIO or precise timing. The experiment is not a permanent daemon, auto-selector or production integration. Mi Router 4 physical handoff test: user-reported PASS; no raw output supplied. SIGKILL cannot guarantee cleanup; reset LEDs manually only after checking no experiment is running. Existing controller, configuration and packaging remain unchanged.

Run `sh manager-test.sh` on the spare Mi Router 4 only after stopping any existing LED controller. Expected five stages and PASS, exit 0, both brightness values 0, then restore the previous service if applicable. Runtime about 15 seconds plus worker shutdown delays. Test Ctrl+C during a white stage separately. Local mock test: `sh tests/manager-test.test.sh`.
