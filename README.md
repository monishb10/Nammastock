# Namma Stock

Namma Stock is a Flutter application foundation for inventory, vendor lists, recurring lists, bills, and cash-flow tracking.

## Folder Structure

- `lib/app.dart`, `lib/main.dart`: application composition and startup.
- `lib/config`: theme, sizing, spacing, and Go Router configuration.
- `lib/core`, `lib/constants`, `lib/utils`: cross-cutting primitives and shared helpers.
- `lib/models`: immutable Equatable data models with JSON conversion.
- `lib/providers`: Riverpod provider declarations.
- `lib/repositories`: Clean Architecture repository boundary.
- `lib/services`: Firebase and device capability service boundaries.
- `lib/screens`, `lib/widgets`: presentation surfaces and reusable components.
- `lib/assets`: fonts, icons, images, and animation assets.

## Architecture

The project follows Clean Architecture. Presentation code consumes Riverpod providers, providers coordinate repositories, repositories abstract data sources, and services isolate Firebase or platform SDKs. This initialization intentionally contains no business logic or feature pages.

## Packages Used

Firebase Core, Authentication, Cloud Firestore, Storage, Cloud Messaging, and Analytics; Riverpod; Go Router; ScreenUtil; Flutter SVG; Google Fonts; Image Picker; Camera; Google ML Kit Text Recognition; Speech To Text; Permission Handler; Shared Preferences; Intl; UUID; Equatable; and Flutter Lints.

## Firebase Setup

1. Install the Firebase CLI and log in.
2. Install FlutterFire CLI with `dart pub global activate flutterfire_cli`.
3. From the project root, run `flutterfire configure`.
4. Allow the CLI to replace `lib/firebase_options.dart` with generated platform options.
5. Add the Firebase project configuration for each target platform as prompted.

`main.dart` initializes Firebase with `DefaultFirebaseOptions.currentPlatform`. No Firebase values are hardcoded in this repository.

## Run Instructions

1. Install the latest stable Flutter SDK and ensure `flutter` is on PATH.
2. Run `flutter pub get`.
3. Complete Firebase setup above.
4. Run `flutter analyze`.
5. Run `flutter run` on a configured device.

No UI pages are implemented yet; route targets are structural stubs awaiting feature work.
