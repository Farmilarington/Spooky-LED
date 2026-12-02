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

This demonstrates a successful foreground prototype test on a second target, including user-reported visual synchronization for the four tested modes. Ctrl+C cleanup, CPU overhead, precise timing and actual restored LED appearance after service restart on this target remain unconfirmed. No changes to the installed controller, its configuration, or autostart were requested or shown. The prototype was not installed as a service.
