<p align="center">
  <a href="https://flutter.dev/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://docs.flutter.dev/logo_dark.png">
      <img alt="Flutter" src="https://docs.flutter.dev/logo.png" width="220">
    </picture>
  </a>
</p>

<h1 align="center">Name Shooter</h1>

<p align="center">
  An offline-first 2D neon arcade letter-shooting game built with <strong>Flutter</strong>, <strong>Flame</strong>, and <strong>Hive CE</strong>.
</p>

---

## Features

- **Name Order Mode**: Shoot the letters of your player name in exact sequence while avoiding decoy letters.
- **15 Shots Mode**: Hit the target letter shown on the HUD within 15 total shots.
- **Bomb & Bonus Survival**: Endless rounds with **Gold Star (`+25`)**, **Gold Shield (`+1 LIFE`)**, and **Red Bomb (`-1 LIFE`)** targets.
- **Offline Local Persistence**: Player profile, settings, high scores, and game history stored locally with Hive CE.
- **Configurable Difficulty & Themes**: Easy, Normal, and Hard difficulties plus Dark & Light arcade themes, sound effects, and haptic feedback.

---

## Prerequisites

Before running or building the project, make sure you have:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart SDK `^3.13.3`)
- [Android Studio](https://developer.android.com/studio) & Android SDK (for Android emulator / APK builds)
- **Java 17** (configured in `android/app/build.gradle.kts`)
- **Git**

Verify your environment:

```bash
flutter doctor
```

---

## 1. Clone & Setup

Clone the repository and install dependencies:

```bash
# Clone using HTTPS
git clone https://github.com/shyamgajera1407/name_letter_shooting_game.git

# Or clone using SSH
# git clone git@github.com:shyamgajera1407/name_letter_shooting_game.git

cd name_letter_shooting_game
flutter pub get
```

---

## 2. Run the App

1. Start an Android emulator or connect a physical Android device with **USB Debugging** enabled.
2. Check available devices:

   ```bash
   flutter devices
   ```

3. Run the app in debug mode:

   ```bash
   flutter run
   ```

   Or run in release mode directly on a device:

   ```bash
   flutter run --release
   ```

---

## 3. Format, Analyze & Test

Run formatting, static analysis, and unit/widget tests:

```bash
dart format .
flutter analyze
flutter test
```

---

## 4. Build Debug APK

To generate a debug APK for quick testing and sharing:

```bash
flutter build apk --debug
```

Output location:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

