# Spooky LED for LuCI (experimental)

Install the base controller on an OpenWrt router with modern JavaScript LuCI, then install this optional add-on:

```sh
sh install.sh
sh install-luci.sh
```

Open **Services → Spooky LED**. If the menu is missing, sign out and back in; use `ubus -v list spooky-led` to check registration. Installation restarts rpcd and may interrupt LuCI sessions.

- English, Russian and Simplified Chinese interface selected from the LuCI/browser language.
- Edit all 46 configuration values, view available physical LED names and triggers, manage service and autostart.
- Save creates a root-only backup at `/etc/spooky-led.conf.bak`. The redesigned view offers Save and restart, Save only, and Discard edits. Save and restart may start a stopped service; Save only does not request a restart. Older packages use separate Save and Restart buttons. The UI writes literal assignments only and replaces custom shell expressions/comments.
- Stop automatic control before hardware preview; preview uses saved LED names and timings. Start again to resume automatic control.
- Select two distinct physical status LED channels. Do not select radio LEDs accidentally.
- RPC permissions grant only fixed methods and separate read/write access. No arbitrary command or filesystem RPC grants.

Remove the optional interface with `sh uninstall-luci.sh` (controller and configuration remain). To remove everything, remove LuCI first, then follow the base uninstall instructions.

This is a source-tree add-on, not an IPK/APK package. Syntax and schema tests do not establish compatibility with every LuCI release; real-device integration testing is pending.
