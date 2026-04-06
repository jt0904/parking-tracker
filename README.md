# ParkTimer - Parking Duration Tracker

A Flutter app that tracks your parking duration with reminder notifications 30 minutes before your time is up.

## Features

- **Quick Start** — Preset buttons (1h, 2h, 3h, 4h) for instant timer start
- **Custom Duration** — Enter any number of minutes
- **Live Countdown** — Real-time timer with progress bar
- **Extend Session** — Add +30min, +1hr, or +2hr with a single tap
- **30-Minute Warning** — Push notification before your parking expires (even when app is closed)
- **Location Note** — Optionally save your parking spot (e.g. "Level B, Spot 42")
- **Dark Mode** — Automatically follows your system theme
- **Persistent State** — Survives app restarts; your session is saved locally

## Screenshots

The app has two main views:
1. **Idle** — Select duration presets or custom minutes, add optional location note
2. **Active** — Large countdown timer, progress bar, session info, extend buttons, stop button

## Prerequisites

- **Flutter SDK** (3.1.0 or higher): <https://docs.flutter.dev/get-started/install>
- **Android SDK / Android Studio** (for Android builds)
- **Xcode** (for iOS builds, macOS only)

## Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/<YOUR_USERNAME>/parking-tracker.git
cd parking-tracker

# 2. Install dependencies
flutter pub get

# 3. Verify your setup
flutter doctor
```

## Build Android APK

```bash
# Debug APK (for testing)
flutter build apk --debug

# Release APK (smaller, optimized)
flutter build apk --release
```

The APK will be at:
```
build/app/outputs/flutter-apk/app-release.apk
```

## Build for iOS (macOS only)

```bash
# Run on a connected device
flutter run --release

# Build an IPA for App Store / TestFlight distribution
flutter build ipa
```

## Installation (Android)

1. Transfer the `.apk` to your phone
2. Enable **Install from Unknown Sources** in your phone settings
3. Tap the `.apk` to install

## Project Structure

```
lib/
├── main.dart                  # App entry, ParkingProvider (state management)
├── models/
│   └── parking_session.dart   # Session data model
├── services/
│   └── notification_service.dart  # Local notification scheduling
└── widgets/
    ├── parking_home.dart      # Main screen (idle/active switch)
    ├── parking_form.dart      # Duration selection UI
    └── parking_active.dart    # Active timer with countdown & extend
```

## Dependencies

| Package | Purpose |
|---|---|
| `flutter_local_notifications` | Schedule push notifications |
| `timezone` | Timezone-aware notification scheduling |
| `shared_preferences` | Persist active session |
| `provider` | State management |
| `intl` | Date/time formatting |

## License

MIT License — feel free to use, modify, and distribute.