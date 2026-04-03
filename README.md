# Micro-Drama Interactive Player

A high-fidelity vertical video playback component built with Flutter, showcasing best-in-class UI/UX polish for a micro-drama platform.

## Features

### 1. Vertical Video Feed
- Full-screen vertical `PageView` with 4 looping video clips
- Snappy page transitions using custom spring-based scroll physics
- Custom shimmer/ghost skeleton loading state (no generic spinner)
- Videos auto-play when in view and pause when swiped away

### 2. Emotional Micro-Interactions
- **Double-Tap to Like**: A gradient heart icon appears at the exact touch location with spring-based scale overshoot + fade animation
- **Single Tap**: Pause/resume toggle with animated pause icon overlay
- **Custom Progress Bar**: A `CustomPainter`-based progress bar that expands vertically when scrubbing, showing a floating time preview (e.g., `00:05 / 00:15`) that follows finger position
- Buffered progress visualization

### 3. Retention Paywall
- Triggers automatically at the 10-second mark of any video
- Background blurs in real-time using `BackdropFilter`
- Paywall card slides up with an overshoot/bounce curve
- "Unlock Episode" CTA button features a continuous shimmer light sweep every 3 seconds
- Dismissible via "Maybe Later" to restart or "Unlock" to continue

## Architecture

```
lib/
├── main.dart                          # App entry point
├── models/
│   └── video_item.dart                # Video data model
├── controllers/
│   └── video_feed_controller.dart     # Video playback business logic
├── screens/
│   └── video_feed_screen.dart         # Main screen with PageView
└── widgets/
    ├── video_player_card.dart         # Individual video player + all overlays
    ├── shimmer_loading.dart           # Custom shimmer/ghost loading skeleton
    ├── heart_animation.dart           # Double-tap heart with spring physics
    ├── video_progress_bar.dart        # Custom-painted scrubbing progress bar
    ├── video_overlay_ui.dart          # Title, episode label, action buttons
    ├── paywall_overlay.dart           # Blur + slide-up paywall card
    └── shimmer_button.dart            # CTA button with continuous shimmer
```

## Prerequisites

- **Flutter SDK** >= 3.10 (tested with 3.41.6)
- **Dart SDK** >= 3.0
- **Xcode** (for iOS) or **Android Studio** (for Android)
- Internet connection (videos are streamed from Google's sample CDN)

## Getting Started

### 1. Clone / Navigate to the project

```bash
cd /path/to/rusk
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run on iOS Simulator

```bash
# Open iOS Simulator
open -a Simulator

# Run the app
flutter run
```

### 4. Run on Android Emulator

```bash
# List available emulators
flutter emulators

# Launch an emulator
flutter emulators --launch <emulator_id>

# Run the app
flutter run
```

### 5. Run on Chrome (Web)

```bash
flutter run -d chrome
```

### 6. Run on macOS Desktop

```bash
flutter run -d macos
```

## Usage

- **Swipe up/down** to navigate between videos
- **Double-tap** anywhere to trigger the heart animation at that position
- **Single-tap** to pause/resume playback
- **Drag horizontally** on the progress bar at the bottom to scrub through the video
- At the **10-second mark**, a paywall overlay appears - tap "Unlock Episode" to continue or "Maybe Later" to restart
