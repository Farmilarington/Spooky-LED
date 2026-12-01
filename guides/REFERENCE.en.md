# Spooky LED — Reference

[Back to start](../README.md)

## Hardware discovery and diagnostics

`spooky-led leds` lists LED names, brightness limits and kernel triggers. `spooky-led detect` suggests a pair only when exactly one suitable blue and amber/yellow/orange status channel is found; it never changes configuration. `spooky-led doctor` checks the saved profiles against the available triggers and reports missing ZMS support. Mandatory startup checks validate the LED pair and core polling settings. Optional trigger or ZMS warnings do not block startup. Manual upgrades preserve the existing running and autostart choices. In LuCI, review the detected pair and compatibility report, save explicitly, then restart. Two distinct LED channels are still required; an unsupported color or trigger must be reconfigured manually.

## Configuration

Use the [first-start guide](START.en.md#setup) for installation and basic setup.

Edit `/etc/spooky-led.conf`. The default profile is:

```sh
NORMAL_COLOR=blue
NORMAL_EFFECT=heartbeat
TESTING_COLOR=white
TESTING_EFFECT=breath
ERROR_COLOR=orange
ERROR_EFFECT=fast
PRIORITY=error
POLL_SECONDS=10
```

Restart the service after editing: `/etc/init.d/spooky-led restart`.

For other routers, set `BLUE_LED` and `ORANGE_LED` to names under `/sys/class/leds/`. The two channels are independent; `white` enables both, and the actual color depends on hardware. `REQUIRE_VPN=0` monitors Steer without requiring its main VPN.

## Appearance presets

Choose Heartbeat, Ghost, Stealth, Cyberpunk, Minimal or Network Monitor in LuCI or the online configurator. Export appearance as JSON or paste a shared preset. Imports accept only LED colors, effects and timings; hardware names, VPN settings, detector switches and network addresses stay unchanged. Presets update the form only; review and save explicitly. Network Monitor requires the netdev trigger. RGB hardware is not supported by this two-channel controller.

## Find your style

**Heartbeat** — The everyday choice. Blue heartbeat, white testing, fast orange warning.

*Something in the machine is alive.*

**Ghost** — For a calmer setup. White breathing, white testing wave, double orange error flash.

*The ghost is in the shell.*

**Stealth** — For bedrooms and dark setups. Normal and testing stay dark; a short orange pulse signals an error.

*Seen by nobody. Listening to nothing but its own status.*

**Cyberpunk** — For a custom desk or field rig. Irregular blue pulses, white testing wave, triple orange error flash.

*Night City called. Your router declined the connection.*

**Minimal** — For people who want readable status without constant flashing. Solid blue, slow white testing, solid orange error.

*Less light, more signal.*

**Network Monitor** — For watching interface link/activity. Blue netdev, white testing heartbeat, fast orange error. Requires the netdev trigger.

*A heartbeat measured in packets.*

Presets change the four main profiles, not the monitoring mode or additional event profiles. White enables both channels; actual color depends on hardware. Stealth is not a universal lights-off switch. Network Monitor requires netdev.

## Effects

| Effect | Description |
| --- | --- |
| `steady` | Constant light |
| `heartbeat` | Heartbeat |
| `breath` | Breathing or pulse-wave fallback |
| `wave` | Variable-length pulse wave |
| `slow` | Slow blink |
| `fast` | Fast blink |
| `double` | Double flash |
| `triple` | Triple flash |
| `pulse` | Short pulse |
| `alternate` | Alternating channels |
| `custom` | Custom pattern |
| `morse` | SOS |
| `timer` | Configurable timer |
| `netdev` | Network activity |
| `wifi-rx / wifi-tx` | Wi-Fi RX / TX |
| `wifi-assoc / wifi-radio` | Wi-Fi association / radio |
| `wifi-tpt` | Wi-Fi throughput activity |
| `activity` | CPU activity (if supported) |
| `off` | Off |

### Custom patterns and night mode

Pairs represent on/off (1/0) and duration in milliseconds. Empty night times disable the schedule.

```sh
TESTING_COLOR=white
TESTING_EFFECT=custom
CUSTOM_STEPS='1 150 0 150 1 300 0 150 1 600 0 800'
NIGHT_START='23:00'
NIGHT_END='07:00'
```

## Manual control

```sh
/etc/init.d/spooky-led stop
spooky-led show white wave
spooky-led show orange fast
spooky-led show blue heartbeat
/etc/init.d/spooky-led start
```

## Automatic detectors (opt-in)

Enable `DETECT_CPU`, `DETECT_THERMAL`, `DETECT_DEVICE` or `DETECT_INTERNET` by setting them to `1` in the config, LuCI or the browser configurator. All are off by default, including network probes. CPU uses `/proc/stat` deltas (default 85%); thermal uses the highest readable Linux thermal zone (default 80°C). Both have 5-point hysteresis. Device alerts compare current dnsmasq DHCP leases with the previous sample; they do not detect static-IP or all live clients. Existing leases do not trigger on startup. ICMP checks the configurable IPv4 endpoint (default 1.1.1.1) every 30 seconds or longer depending on controller polling, with two consecutive failures/recoveries required. It does not prove general internet or VPN availability. Priority: ZMS error/testing/unknown → thermal → internet → CPU → new lease → external event → night → normal. Detectors only run during normal monitoring state. No client identifiers are written to logs or disk by these detectors. Upgrade preserves existing config; missing options default to off.

## Event hooks

`spooky-led event ssh 30` requests an SSH indication for 30 seconds; `spooky-led clear-event` clears it. External scripts can trigger `ssh`, `internet`, `cpu`, `thermal`, `security`, `device`, `update` and `strategy`. These commands are external hooks; CPU, thermal, device and internet also have optional automatic detectors. Optional strategy-change detection is enabled with `STRATEGY_ALERT_SECONDS`. Higher-priority automatic states can override events.

## Uninstall

[Installation / удаление / 卸载](START.en.md)

## Notes

- GPIO LEDs with binary brightness use a pulse wave instead of smooth breathing. Available effects depend on kernel triggers.
- VPN status comes from Steer, not an independent traffic test or kill switch.
- Back up your router configuration before installation. The complete package has not been hardware-tested.

## Disclaimer

User-directed project; source code and documentation generated with ChatGPT (OpenAI). Unofficial, experimental software provided as-is.

[Changelog](../CHANGELOG.md) · [Contributing](../CONTRIBUTING.md)
