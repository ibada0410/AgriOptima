# AgriOptima app

Flutter client for the AgriOptima API. See the [main README](../README.md) for setup.

```bash
flutter pub get
dart run build_runner build          # after changing lib/models
flutter gen-l10n                     # after changing lib/l10n/*.arb
flutter analyze && flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

End-to-end test against a running local API:

```bash
flutter test test/e2e_live_test.dart --dart-define=E2E_API_URL=http://127.0.0.1:8000
```
