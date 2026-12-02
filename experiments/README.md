# Experimental synchronized LED test

Not installed, packaged or called by Spooky LED 0.7.0. Use only on the tested Mi Router 4 or another device after confirming both named status LEDs are binary and that no other process is controlling them. Requires a working /usr/libexec/sleep-coreutils. No automatic dependency installation. Foreground only, finite repeats (1–60); effects wave, breath, heartbeat, slow, fast. Run `sh sync-test.sh wave 5`; Ctrl+C requests stop. Both selected LEDs are cleared on normal exit or handled signal; triggers remain none. SIGKILL or power loss cannot execute cleanup. If a stale /tmp/spooky-sync-test.lock exists, remove it only after confirming the prototype is no longer running. Do not run alongside Spooky LED or another LED manager. Environment overrides are for mock tests only. Not a complete lifecycle manager; no third channel or background service yet.

Mock test: `sh tests/sync-prototype.test.sh`. Physical verification is pending.
