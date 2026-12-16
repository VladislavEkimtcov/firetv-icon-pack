# Line Art TV Icons

A minimalist line-art vector icon pack for Fire TV and Android TV launchers (including [dumbtv](https://github.com/humblemuzzu/dumbtv), Projectivy, Nova, and ADW-compatible TV launchers).

Designed specifically for 1080p and 4K displays where default system bitmap icons (like Alexa Smart Home's 48px assets) upscale with blur. Clean `#FFC2C2C2` line-art vectors render razor sharp at any tile or banner size.

## Included Icons

- **Alexa Smart Home** (`com.amazon.smarthomemapviewapp`)
- **Amazon Fire TV Home** (`com.amazon.tv.launcher`)
- **Fire TV Quick Settings** (`com.amazon.tv.quicksettings_ui`)
- **Prime Video** (`com.amazon.firebat`, `com.amazon.avod`)
- **Instagram TV / Airwave** (`com.instagram.airwave`, `com.instagram.android`)
- **SmartTube** (`org.smarttube.stable`, `org.smarttube.beta`)
- **Acrylic Weather** (`io.github.vladislavekimtcov.acrylicweather`)
- **Broadsheet** (`io.github.vladislavekimtcov.broadsheet`)
- **FireTV Vizio Controls** (`io.github.vladislavekimtcov.vizioir`)

## Architecture & Compatibility

- Follows the industry-standard **ADW / Nova launcher theme specification** (`org.adw.launcher.THEMES` and `com.novalauncher.THEME`).
- Ships standard `res/xml/appfilter.xml` and `assets/appfilter.xml` mapping component activities and package identifiers.
- **Zero background impact:** The pack carries no background services, no broadcast receivers, and requests zero permissions. Can even be disabled via `pm disable-user --user 0 io.github.vladislavekimtcov.firetvicons` and launchers will continue reading its icon resources cleanly.

## Build & Install

```sh
# Build standalone APK
./build.sh

# Install to TV over ADB
./install.sh --tv 10.0.0.12:5555
```

## Setup in dumbtv home

1. Open **Options › Icon pack** on `dumbtv home`.
2. Select **Line Art TV Icons**.
3. Alternatively, specify `icon_pack=io.github.vladislavekimtcov.firetvicons` in `home.conf`.
