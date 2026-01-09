# Intero - Safety OS Mobile App

A mobile-first hazard reporting app that enables workers to report safety issues in under 15 seconds.

## Core Loop
**Open App → Capture Hazard → Submit → See Status Updates**

## Features
- 📸 One-tap camera access
- 🎤 Voice-to-text descriptions
- 💾 Offline-first (saves locally immediately)
- 📊 Real-time status updates
- ⚡ <15 second reporting flow

## Tech Stack
- **Framework**: Flutter (iOS + Android)
- **Storage**: Hive (local persistence)
- **Camera**: `camera` package
- **Audio**: `record` package

## Getting Started

### Prerequisites
- Flutter SDK (latest stable)
- Xcode (for iOS)
- Android Studio (for Android)

### Installation

```bash
# Clone the repository
cd intero-app

# Install dependencies
flutter pub get

# Generate Hive adapters
dart run build_runner build

# Run on iOS Simulator
flutter run -d ios

# Run on Android Emulator
flutter run -d android
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── hazard_report.dart    # Data model
├── services/
│   ├── report_service.dart   # Persistence layer
│   └── status_simulator.dart # Mocked status updates
├── screens/
│   ├── home_screen.dart      # Main CTA
│   ├── camera_screen.dart    # Photo capture
│   ├── voice_screen.dart     # Voice recording
│   ├── review_screen.dart    # Preview & send
│   ├── confirmation_screen.dart # Success state
│   └── feed_screen.dart      # Report history
└── widgets/
    ├── status_pill.dart      # Status indicator
    ├── report_card.dart      # Feed item
    └── waveform_painter.dart # Audio visualization
```

## Screens

| Screen | Purpose |
|--------|---------|
| Home | Big "Report" button + recent activity |
| Camera | Full-screen capture, minimal UI |
| Voice | Hold-to-speak with waveform |
| Review | Preview + editable transcript |
| Confirmation | Success animation, auto-redirect |
| Feed | Chronological report list |

## Status Flow

Reports progress through these statuses:
1. **Pending** → Initial state
2. **Acknowledged** → ~5 seconds (simulated)
3. **In Progress** → ~15 seconds
4. **Fixed** → ~30 seconds

## Post-v1 TODOs

- [ ] Real speech-to-text API integration
- [ ] Backend sync with upload queue
- [ ] Push notifications via Firebase
- [ ] Location capture from GPS
- [ ] Video recording option
- [ ] User authentication

## License

Proprietary - All rights reserved
