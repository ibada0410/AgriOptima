/// Runs the real app on an Android device or emulator against a RUNNING API, with the real
/// plugins (secure storage, GPS) and real network.
///
/// ```
/// emulator -avd NAME -no-passive-gps       # otherwise it overrides the test position
/// adb emu geo fix 73.0850 31.4187          # longitude latitude; repeat while testing
/// flutter test integration_test/device_test.dart -d emulator-5554 \
///     --dart-define=E2E_LAT=31.4187 --dart-define=E2E_LON=73.0850
/// ```
///
/// A fresh install asks for the location permission during the test: allow it on the device (the
/// test cannot answer system dialogs). Google's "location accuracy" consent may be declined.
/// It creates a throw-away account, so only point it at a local development API.
library;

import 'dart:math';

import 'package:agrioptima/core/storage.dart';
import 'package:agrioptima/main.dart' as app;
import 'package:agrioptima/router.dart';
import 'package:agrioptima/state/providers.dart';
import 'package:agrioptima/app.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const expectedLat = String.fromEnvironment('E2E_LAT', defaultValue: '31.4187');
const expectedLon = String.fromEnvironment('E2E_LON', defaultValue: '73.0850');

Future<void> waitFor(WidgetTester tester, Finder finder, {String? what, int seconds = 60}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 500));
      return;
    }
  }
  final shown = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).nonNulls.take(50);
  fail('Timed out waiting for ${what ?? finder}. On screen: ${shown.join(' | ')}');
}

/// Scrolls the page (drag in the side margin, so maps do not take the gesture).
Future<void> reveal(WidgetTester tester, Finder finder) async {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  // On a real screen the page can still shift (map tiles, new text) and a lazy list then drops
  // the widget that was just found, so look again a few times.
  for (var attempt = 0; attempt < 3; attempt++) {
    for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
      await tester.dragFrom(Offset(6, size.height / 2), const Offset(0, -220));
      await tester.pump(const Duration(milliseconds: 250));
    }
    await waitFor(tester, finder);
    if (finder.evaluate().isEmpty) continue;
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 600));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Could not bring $finder onto the screen');
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> type(WidgetTester tester, String key, String text) async {
  await reveal(tester, find.byKey(Key(key)));
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 300));
  FocusManager.instance.primaryFocus?.unfocus(); // close the keyboard
  await tester.pump(const Duration(milliseconds: 600));
}

void step(String text) => debugPrint('DEVICE  $text');

bool hasUrdu(String text) => text.runes.any((r) => r >= 0x0600 && r <= 0x06FF);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up, GPS farm, advice, plan, market, mandi and Urdu on a real device', (tester) async {
    await const SecureTokenStore().write(null); // start logged out
    await app.main();
    await waitFor(tester, find.byKey(const Key('welcome-register')), what: 'welcome screen');
    final container = ProviderScope.containerOf(tester.element(find.byType(AgriOptimaApp)));
    await container.read(settingsProvider.notifier).setLanguage('en');
    await tester.pump(const Duration(seconds: 1));

    // 1. sign up (random throw-away credentials, never printed)
    await tapOn(tester, find.byKey(const Key('welcome-register')));
    final random = Random.secure();
    final secret = List.generate(20, (_) => 'abcdefghjkmnpqrstuvwxyz23456789'[random.nextInt(31)]).join();
    await type(tester, 'username', 'device_${secret.substring(0, 8)}');
    await type(tester, 'password', secret);
    await tapOn(tester, find.byKey(const Key('auth-submit')));
    await waitFor(tester, find.byKey(const Key('add-first-farm')), what: 'empty dashboard');
    step('signed up against the API');

    // 2. farm from the device's GPS
    await tapOn(tester, find.byKey(const Key('add-first-farm')));
    await tapOn(tester, find.byKey(const Key('use-gps')));
    final pin = find.textContaining(RegExp(r'^\d+\.\d{4}, \d+\.\d{4}$'));
    await waitFor(tester, pin, what: 'GPS position', seconds: 70);
    final parts = tester.widget<Text>(pin).data!.split(', ').map(double.parse).toList();
    expect(parts[0], closeTo(double.parse(expectedLat), 0.002));
    expect(parts[1], closeTo(double.parse(expectedLon), 0.002));
    step('GPS gave ${parts[0]}, ${parts[1]}');
    await type(tester, 'farm-name', 'GPS field');
    await type(tester, 'farm-area', '12');
    await tapOn(tester, find.byKey(const Key('save-farm')));
    await waitFor(tester, find.textContaining('Soil pH:'), what: 'soil card');
    step('farm saved from GPS');

    // 3. soil report
    final router = container.read(routerProvider);
    await tapOn(tester, find.byKey(const Key('soil-card')));
    await waitFor(tester, find.textContaining('Likely within'));
    step('soil report shown');
    router.pop();
    await tester.pump(const Duration(seconds: 1));

    // 4. crop forecast, with the honesty warning for wheat
    await tapOn(tester, find.byKey(const Key('nav-crops')));
    await tapOn(tester, find.byKey(const Key('crop-wheat')));
    await reveal(tester, find.byKey(const Key('forecast-warnings')));
    await reveal(tester, find.textContaining(RegExp('(raised|lowered) yield by')));
    step('forecast, warnings and reasons shown');
    router.pop();
    await tester.pump(const Duration(seconds: 1));

    // 5. planting plan
    await tapOn(tester, find.byKey(const Key('nav-plan')));
    await tapOn(tester, find.byKey(const Key('make-plan')));
    await reveal(tester, find.byKey(const Key('save-plan')));
    await tester.tap(find.byKey(const Key('save-plan')));
    await waitFor(tester, find.text('Plan saved'));
    step('plan computed and saved');

    // 6. best market and route
    await tapOn(tester, find.byKey(const Key('nav-sell')));
    await tapOn(tester, find.byKey(const Key('find-markets')));
    await reveal(tester, find.byKey(const Key('mandi-0')));
    final best = find
        .descendant(of: find.byKey(const Key('mandi-0')), matching: find.byType(Text))
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .nonNulls
        .join(' / ');
    step('best market: $best');
    await tapOn(tester, find.byKey(const Key('compare-routes')));
    await reveal(tester, find.text('Route choices'));

    // 7. prices
    await tapOn(tester, find.byKey(const Key('nav-prices')));
    await waitFor(tester, find.byType(LineChart));
    step('route choices and price chart shown');

    // 8. digital mandi: publish a lot
    await tapOn(tester, find.byKey(const Key('nav-home')));
    await tapOn(tester, find.byKey(const Key('open-mandi')));
    await waitFor(tester, find.byKey(const Key('practice-notice')));
    await tapOn(tester, find.byKey(const Key('new-listing')));
    await type(tester, 'lot-quantity', '50');
    await type(tester, 'lot-reserve', '3900');
    await tapOn(tester, find.byKey(const Key('publish-lot')));
    await waitFor(tester, find.byKey(const Key('new-listing')));
    await tester.tap(find.byKey(const Key('mandi-tab-1')));
    await waitFor(tester, find.textContaining('50.0 maunds'), what: 'my published lot');
    await tester.tap(find.textContaining('50.0 maunds').first);
    await tapOn(tester, find.byKey(const Key('cancel-listing')));
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await waitFor(tester, find.textContaining('Withdrawn'));
    step('lot published and withdrawn');
    router.go('/home');
    await tester.pump(const Duration(seconds: 1));

    // 9. Urdu: screens turn right-to-left and server messages arrive in Urdu
    await container.read(settingsProvider.notifier).setLanguage('ur');
    await tester.pump(const Duration(seconds: 2));
    await tapOn(tester, find.byKey(const Key('nav-crops')));
    await tapOn(tester, find.byKey(const Key('crop-wheat')));
    await reveal(tester, find.byKey(const Key('forecast-warnings')));
    final warnings = find
        .descendant(of: find.byKey(const Key('forecast-warnings')), matching: find.byType(Text))
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .where((t) => t.startsWith('•'))
        .toList();
    expect(warnings, isNotEmpty);
    expect(warnings.every(hasUrdu), isTrue, reason: warnings.join('\n'));
    expect(Directionality.of(tester.element(find.byKey(const Key('forecast-warnings')))), TextDirection.rtl);
    step('Urdu server warnings: ${warnings.first}');
    await container.read(settingsProvider.notifier).setLanguage('en');
    router.go('/home');
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    step('done');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
