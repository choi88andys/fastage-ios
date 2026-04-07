# Fastage

Intermittent fasting timer for iOS with real-time stage education,
Live Activity, Apple Watch companion, and optional glucose tracking.

Built with SwiftUI + SwiftData. Privacy-first — all data stays on device.

## Screenshots

<p>
  <img src="screenshots/01_timer.png" width="200">
  <img src="screenshots/04_history.png" width="200">
  <img src="screenshots/05_achievements.png" width="200">
  <img src="screenshots/07_weight_glucose.png" width="200">
  <img src="screenshots/06_glucose_insights.png" width="200">
  <img src="screenshots/08_live_activity.jpeg" width="200">
</p>

## Features

- **7-Stage Fasting Education** — Fed State, Early Fasting, Fat Burning,
  Ketosis, Deep Ketosis, Autophagy, Deep Autophagy
- **Live Activity & Dynamic Island** — timer persists on Lock Screen
- **Apple Watch Companion** — start/stop from wrist with real-time sync
- **Home & Lock Screen Widgets** — small, medium, circular, inline, rectangular
- **HealthKit Integration** — weight trends and glucose monitoring
- **Glucose Tracking (Premium)** — CGM + manual entry on a unified chart
- **15 Achievements** — streaks, duration milestones, plan exploration
- **Korean + English** — full localization

## Requirements

- iOS 17.0+ / watchOS 10.0+
- Xcode 16.0+
- Swift 5.9+

## Getting Started

```bash
# Install XcodeGen (if not installed)
brew install xcodegen

# Generate Xcode project
xcodegen generate

# Open in Xcode
open FastingTimer.xcodeproj
```

Set your Development Team in Xcode (Signing & Capabilities), then build and run.

## Architecture

| Layer | Technology |
|-------|-----------|
| UI | SwiftUI with `@Observable` |
| Data | SwiftData with `@Query` |
| State | MVVM with `@MainActor` |
| Sync | WatchConnectivity + `NotificationCenter` bridge |
| Timer | `TimelineView` + persisted `startDate` (survives app termination) |
| Widget | App Group UserDefaults + `Text(timerInterval:)` |
| Design | 3-layer token system (Primitive / Semantic / Component) |

## Project Structure

```
FastingTimer/
  Views/            # SwiftUI views organized by feature
  ViewModels/        # @Observable view models
  Models/            # SwiftData models
  Services/          # HealthKit, StoreKit, Keychain, Notification, etc.
  DesignSystem/      # Color, typography, spacing tokens
  Constants/         # App configuration, localized strings
  Extensions/        # Date, String helpers
FastingTimerWidget/  # Home screen and Lock Screen widgets
FastingTimerWatch/   # Apple Watch companion app
FastingTimerTests/   # Unit tests (Models/, ViewModels/, Services/, Utilities/)
Shared/              # Code shared across all targets
```

## Testing

```bash
xcodebuild -project FastingTimer.xcodeproj \
  -scheme FastingTimer \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  test CODE_SIGNING_ALLOWED=NO
```

27 test files covering ViewModels, Services, and Models
using Swift Testing framework (`@Test`, `@Suite`, `#expect`).

## License

MIT License — see [LICENSE](LICENSE) for details.
