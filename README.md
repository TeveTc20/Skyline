# Skyline

**A premium macOS menu bar timezone companion.**

Skyline lives in your menu bar and gives you instant access to world clocks, time conversion, and availability status for cities across every timezone. Built natively with Swift and SwiftUI — no Electron, no web views, no dependencies.

![macOS](https://img.shields.io/badge/macOS-13.0%2B-blue?style=flat-square&logo=apple)
![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange?style=flat-square&logo=swift)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

### [![Download Skyline](https://img.shields.io/badge/Download-Skyline%20v1.0.0-blue?style=for-the-badge&logo=apple)](https://github.com/TeveTc20/Skyline/releases/latest/download/Skyline.dmg)

> **Install:** Download the DMG, open it, drag Skyline to Applications, and launch. Look for the globe icon in your menu bar.

---

## Features

### Core
- **Menu bar app** — No dock icon, lives entirely in the menu bar
- **470+ cities** worldwide with proper timezone abbreviations (IST, JST, CET, EST, etc.)
- **Country flag emojis** for every city
- **Real-time updates** — Time ticks every second with a pulsing colon separator
- **Global hotkey** — `Cmd+Shift+T` toggles the popover from anywhere

### Visual
- **Sun/Moon arc** — Animated arc in the header showing the sun or moon position throughout the day
- **24h day/night timeline** — Each city row has a gradient strip showing dawn, day, sunset, dusk, and night with a glowing dot for the current time
- **Time-of-day theming** — 6 distinct color schemes (dawn, morning, day, golden hour, dusk, night) with subtle translucent gradients
- **Glassmorphism** — Frosted glass background with a refined indigo/lavender tint
- **Staggered animations** — City rows cascade in on popover open

### Productivity
- **Availability indicator** — Green/orange/red dot showing if it's business hours (9-5), fringe hours, or off-hours for each city
- **Time difference** — Shows offset relative to your local timezone (e.g. "+5HRS", "-3H 30M")
- **Tomorrow/Yesterday badges** — When a city is on a different calendar day
- **Pin favorites** — Star important cities to keep them pinned to the top
- **Time Converter** — Type any time (e.g. "3pm", "15:00") and instantly see the equivalent in all your cities
- **Time Travel** — Slider to preview all times up to +24 hours in the future
- **Click to copy** — Tap any city to copy its formatted time to clipboard
- **Share all** — One-click copy of all city times as formatted text
- **Sort options** — Sort by custom order, name, or UTC offset

### Polish
- **Compact mode** — Toggle between detailed and dense views
- **Right-click menu** — Quick access to all city times without opening the popover
- **Right-click rows** — Pin, copy, or remove cities via context menu
- **Timezone tooltip** — Hover over any timezone badge to see its full name (e.g. "Israel Standard Time")
- **Search by city, country, or timezone** abbreviation
- **Persistent settings** — All preferences saved across sessions

---

## Installation

### Quick Build (recommended)

```bash
git clone https://github.com/YOUR_USERNAME/skyline.git
cd skyline/Skyline
chmod +x build.sh
./build.sh
```

The app will be built and launched automatically. Look for the globe icon in your menu bar.

### Manual Build

```bash
cd Skyline

# Create app bundle
mkdir -p build/Skyline.app/Contents/MacOS build/Skyline.app/Contents/Resources

# Compile
xcrun swiftc \
    -o build/Skyline.app/Contents/MacOS/Skyline \
    -parse-as-library \
    -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk \
    -target arm64-apple-macosx13.0 \
    -Xfrontend -vfsoverlay -Xfrontend vfs-overlay.yaml \
    Sources/OrbitTimeApp.swift \
    Sources/AppDelegate.swift \
    Sources/Models/CityTimezone.swift \
    Sources/Models/CityDatabase.swift \
    Sources/Models/TimeColorEngine.swift \
    Sources/Models/TimezoneStore.swift \
    Sources/Views/ContentView.swift \
    Sources/Views/TimezoneRowView.swift \
    Sources/Views/SearchBarView.swift \
    Sources/Views/TimeTravelSlider.swift \
    Sources/Views/SkylineLogoView.swift \
    Sources/Views/LocalTimeHeaderView.swift \
    Sources/Views/DayNightBar.swift \
    Sources/Views/MeetingPlannerView.swift \
    Sources/Views/MiniClockView.swift \
    Sources/Views/SunArcView.swift \
    Sources/Views/TimeConverterView.swift

# Copy Info.plist
cp Resources/Info.plist build/Skyline.app/Contents/Info.plist

# Launch
open build/Skyline.app
```

> **Note:** If you encounter a `SwiftBridging` module error, the included `vfs-overlay.yaml` handles it automatically. This is a known Apple CommandLineTools bug.

### Requirements

- macOS 13.0 (Ventura) or later
- Xcode Command Line Tools (`xcode-select --install`)
- Apple Silicon or Intel Mac

---

## Usage

| Action | How |
|---|---|
| Open popover | **Click** the menu bar icon |
| Quick glance | **Right-click** the menu bar icon |
| Toggle from anywhere | **Cmd+Shift+T** |
| Add a city | Type in the search bar |
| Copy a city's time | **Click** any city row |
| Pin a city | **Right-click** a row → Pin to Top |
| Remove a city | **Hover** → click X, or **right-click** → Remove |
| Time travel | Drag the slider at the bottom |
| Convert a time | Expand "Time Converter" and type e.g. `3pm` |
| Switch to compact view | Click the expand/compress icon in the header |
| Change sort order | Click the sort icon in the header |
| Copy all times | Click the copy icon in the header |

---

## Project Structure

```
Skyline/
├── build.sh                              # Build & launch script
├── vfs-overlay.yaml                      # CommandLineTools workaround
├── Resources/
│   └── Info.plist                        # LSUIElement=true (no dock icon)
└── Sources/
    ├── OrbitTimeApp.swift                # Entry point
    ├── AppDelegate.swift                 # NSStatusItem, popover, global hotkey
    ├── Models/
    │   ├── CityTimezone.swift            # City model, formatting, availability
    │   ├── CityDatabase.swift            # 470+ cities with country codes
    │   ├── TimeColorEngine.swift         # 6-period day/night color system
    │   └── TimezoneStore.swift           # State management, persistence, sorting
    └── Views/
        ├── ContentView.swift             # Main popover layout
        ├── LocalTimeHeaderView.swift     # Hero time display with sun arc
        ├── TimezoneRowView.swift         # City row (detailed + compact)
        ├── SearchBarView.swift           # City search with live results
        ├── TimeTravelSlider.swift        # Future time preview slider
        ├── TimeConverterView.swift       # Quick time conversion tool
        ├── DayNightBar.swift             # 24h timeline gradient strip
        ├── SunArcView.swift              # Sun/moon position arc
        ├── MiniClockView.swift           # Analog clock face
        ├── MeetingPlannerView.swift      # Business hours overlap
        └── SkylineLogoView.swift         # Logo renderer
```

---

## Tech Stack

- **Swift** — Native, no dependencies
- **SwiftUI** — All views
- **AppKit** — `NSStatusItem`, `NSPopover`, `NSVisualEffectView`
- **Carbon** — Global keyboard shortcut (`Cmd+Shift+T`)
- **UserDefaults** — Persistence for cities, pins, sort mode, compact mode

---

## Support

If you find Skyline useful, consider supporting the development:

[![Donate](https://img.shields.io/badge/Donate-PayPal-blue?style=for-the-badge&logo=paypal)](https://www.paypal.com/donate/?hosted_button_id=DMT73NQXDQ882)

---

## License

MIT License. See [LICENSE](LICENSE) for details.
