# Building for iPhone

**Status: never built or run on iOS.** Apple's tools run only on macOS and this project was developed on
Windows. The Android build and the Dart tests do not prove the iOS build works.

## What was checked on Windows

* `ios/Runner/Info.plist` parses and has the location-permission text, local-network access for a
  development server, and the `en` and `ur` localisations.
* Every iOS plugin in use asks for iOS 13 or lower; the app targets iOS 15.0.

## Option A: a Mac

Needs Xcode (from the App Store), and Flutter 3.47.7.

```bash
cd mobile
flutter pub get
open -a Simulator
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

Device test, with the API running (set a simulator location first under Features → Location → Custom, using
the same numbers):

```bash
flutter test integration_test/device_test.dart -d <simulator id> \
  --dart-define=API_BASE_URL=http://localhost:8000 --dart-define=E2E_LAT=31.4187 --dart-define=E2E_LON=73.0850
```

On a real iPhone: open `ios/Runner.xcworkspace` in Xcode, choose your team under *Signing & Capabilities*
(a free Apple ID can sign for your own phone for a few days), change the bundle identifier if Apple says it
is taken, and run. A phone reaches a development API at your computer's LAN address.

## Option B: no Mac (compile check only)

Push the repository to GitHub and start the workflow **iOS build** (`.github/workflows/ios.yml`). It
analyses, tests and compiles on a macOS runner without signing. This proves it compiles; the result cannot be
installed. macOS runner minutes may count against your plan.

## Before publishing

* An Apple Developer Program membership, your own bundle identifier, icons and a privacy description.
* An HTTPS API address (`--dart-define=API_BASE_URL=...`).
