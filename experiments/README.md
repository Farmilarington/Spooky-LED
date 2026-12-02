# Experimental synchronized LED test

Not installed, packaged or called by Spooky LED 0.7.0. Use only on the tested Mi Router 4 or another device after confirming both named status LEDs are binary and that no other process is controlling them. Requires a working /usr/libexec/sleep-coreutils. No automatic dependency installation. Foreground only, finite repeats (1–60); effects wave, breath, heartbeat, slow, fast. Run `sh sync-test.sh wave 5`; Ctrl+C requests stop. Both selected LEDs are cleared on normal exit or handled signal; triggers remain none. SIGKILL or power loss cannot execute cleanup. If a stale /tmp/spooky-sync-test.lock exists, remove it only after confirming the prototype is no longer running. Do not run alongside Spooky LED or another LED manager. Environment overrides are for mock tests only. Not a complete lifecycle manager; no third channel or background service yet.

Mock test: `sh tests/sync-prototype.test.sh`. Mi Router 4: all five finite modes and Ctrl+C cleanup reported working by the tester. AX3000T: four foreground modes completed without reported errors and displayed correctly according to the tester; existing service restored to running. Exact latency, repeated effect handoff and daemon integration remain pending.

AX3000T follow-up: Breath completed (exit 0 on ten-repeat run), both brightness values returned to zero, and original service restarted. Ten-second CPU samples: 0.76% idle / 1.41% active (+0.65 percentage points). See [hardware report](../guides/hardware/ax3000t-sync.md) for limitations.

Existing AX3000T service stop and restoration: PASS (two inactive/running cycles in the terminal log, explicitly confirmed by the tester). Integrated Sync Engine service lifecycle remains pending.

AX3000T Ctrl+C interruption: PASS, explicitly confirmed by the tester without raw terminal output. Exact stop latency and integrated daemon lifecycle remain pending.

Service stop and restoration: PASS on both hardware targets per tester clarification; AX3000T has accompanying terminal output, Mi Router 4 is user-reported. Integrated daemon tests remain pending.
