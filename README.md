# Just Flip

A Flutter coin toss app with a flip animation, head/tail counters, and light/dark theme support.

## Features

- **Animated coin flip** – Tap to toss; the coin flips and lands on either heads (H) or tails (T).
- **Counters** – Tracks heads and tails; long-press either counter to reset.
- **Theme** – Follows system light/dark theme by default, with a toggle to switch manually.
- **Safe area** – Layout respects device safe areas (notches, home indicators).

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>=3.0.0)

### Run the app

```bash
flutter pub get
flutter run
```

Choose a device (e.g. `-d macos`, `-d chrome`, or a connected phone).

### Build

- **Android:** `flutter build apk` or `flutter build appbundle`
- **iOS:** `flutter build ios`
- **macOS:** `flutter build macos`
- **Web:** `flutter build web`

## Project structure

- `lib/main.dart` – App entry, theme (light/dark), and navigation.
- `lib/main_page/main_page.dart` – Main screen: coin animation, toss button, counters, theme toggle.

## Regenerating the app icon

The app icon is generated from `assets/app_icon.png` using [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons). To regenerate after changing the image:

```bash
dart run flutter_launcher_icons
```

## License

This project is for practice/learning. Use and modify as you like.
