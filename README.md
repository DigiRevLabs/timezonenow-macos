# TimezoneNow for macOS — by [DigiRevLabs](https://digirevlabs.com)

> **Part of the [DigiRevLabs](https://digirevlabs.com) Open-Source Suite** — Explore more native apps, browser tools, and retro games at **[digirevlabs.com](https://digirevlabs.com)**.

A fast, native macOS menu-bar & floating world clock with a live meeting-time scrubber by **DigiRevLabs**.

- **Interactive Time Scrubber:** Drag `-12h` to `+12h` in 15-minute increments to find overlapping working hours across global teams.
- **Day/Night + Working Hours:** Instant sun/moon indicators and green 9am–6pm local-time dots.
- **1-Click Copy:** Click any city to copy its formatted time, or click **Copy All** for Slack/email invites.
- **100% Offline, Zero Tracking:** Pure Swift 6 + SwiftUI with zero third-party dependencies.

## Compatibility
- **macOS 13.0 Ventura or later** — Universal Binary (**Apple Silicon & Intel Macs**)

## Build & Run
```bash
git clone https://github.com/DigiRevLabs/timezonenow-macos.git
cd timezonenow-macos
swift test
bash scripts/bundle-app.sh 0.1.1
open dist/TimezoneNow.app
```

> **Gatekeeper note for unsigned GitHub builds:** After moving `TimezoneNow.app` into `/Applications`, run `xattr -cr /Applications/TimezoneNow.app` once.

## License
MIT License — Copyright (c) 2026 [DigiRevLabs](https://digirevlabs.com).

