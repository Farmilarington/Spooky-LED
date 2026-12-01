# Publishing permanent beta downloads (maintainer only)

The current beginner guide links to successful CI artifacts, which expire and require GitHub sign-in. To make the same binaries permanently available without sign-in, publish the existing tested beta, not a new software version.

1. Open https://github.com/Farmilarington/Spooky-LED/actions/runs/46705696802 and download both artifact ZIPs (IPK and APK). Keep them intact; each contains its own SHA256SUMS.
2. Open https://github.com/Farmilarington/Spooky-LED/releases/new and choose a new tag such as `v0.7.0-beta` targeting the exact tested source commit `af439d1310ae9e329795e66fc7ee8767246a58e24a7c009c0b7e9891a3138606`.
3. Title: Spooky LED 0.7.0 Beta. Mark as pre-release. Note that CI and SDK builds passed, physical router installation has not been fully verified.
4. Attach the two downloaded ZIPs named `spooky-led-24.10.8-ipk.zip` and `spooky-led-25.12.6-apk.zip`. Publish after reviewing.
5. Verify the public release asset URLs in a logged-out browser, then replace the temporary artifact links in the three READMEs and START guides. Keep the pinned source archive and SHA256SUMS instructions.

Do not publish packages from a different commit under the same tag. Do not mark the beta stable or claim that packages have been hardware-tested.
