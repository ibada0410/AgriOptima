/// End-to-end walk through the real app against a RUNNING API (map tiles are blanked):
/// sign up -> farm -> soil -> crop advice -> plan -> market route -> prices.
///
///   flutter test test/e2e_live_test.dart --dart-define=E2E_API_URL=http://127.0.0.1:8000
///
/// Skipped when E2E_API_URL is not given. Creates a throw-away account on that server,
/// so only point it at a local development API.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:agrioptima/app.dart';
import 'package:agrioptima/core/storage.dart';
import 'package:agrioptima/router.dart';
import 'package:agrioptima/state/providers.dart';
import 'package:agrioptima/widgets/map.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const apiUrl = String.fromEnvironment('E2E_API_URL');

/// Lets real network traffic happen while pumping frames, until [finder] appears.
Future<void> waitFor(WidgetTester tester, Finder finder, {String? what}) async {
  for (var i = 0; i < 600; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 400)); // finish animations
      return;
    }
  }
  final shown = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).nonNulls.take(40);
  fail('Timed out waiting for ${what ?? finder}. On screen: ${shown.join(' | ')}');
}

/// Scrolls down (fetching data as needed) until [finder] exists, then shows it.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
    await tester.dragFrom(Offset(6, size.height / 2), const Offset(0, -200));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 500));
}

void step(String text) => debugPrint('E2E  $text');

List<String> textsUnder(Finder finder) => find
    .descendant(of: finder, matching: find.byType(Text))
    .evaluate()
    .map((e) => (e.widget as Text).data)
    .nonNulls
    .toList();

void main() {
  testWidgets('farm to market against the live API', skip: apiUrl.isEmpty, (tester) async {
    HttpOverrides.global = null; // allow real HTTP in this test only
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await testPrefs({'api_url': apiUrl});
    final container = ProviderContainer(retry: (_, _) => null, overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
      initialTokenProvider.overrideWithValue(null),
      tileProviderProvider.overrideWithValue(BlankTiles.new),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const AgriOptimaApp()));

    // 1. sign up (random throw-away credentials, never printed)
    await waitFor(tester, find.byKey(const Key('demo-badge')), what: 'demo badge from /health');
    await tapOn(tester, find.byKey(const Key('welcome-register')));
    await waitFor(tester, find.byKey(const Key('username')), what: 'sign-up form');
    final random = Random.secure();
    final secret = List.generate(20, (_) => 'abcdefghjkmnpqrstuvwxyz23456789'[random.nextInt(31)]).join();
    await tester.enterText(find.byKey(const Key('username')), 'e2e_${secret.substring(0, 8)}');
    await tester.enterText(find.byKey(const Key('password')), secret);
    await tapOn(tester, find.byKey(const Key('auth-submit')));
    await waitFor(tester, find.byKey(const Key('add-first-farm')), what: 'empty dashboard');
    step('signed up');

    // 2. farm
    await tapOn(tester, find.byKey(const Key('add-first-farm')));
    await waitFor(tester, find.byKey(const Key('farm-map')));
    await tester.tapAt(tester.getCenter(find.byKey(const Key('farm-map'))));
    await tester.pump(const Duration(milliseconds: 600));
    await reveal(tester, find.byKey(const Key('farm-name')));
    await tester.enterText(find.byKey(const Key('farm-name')), 'E2E field');
    await reveal(tester, find.byKey(const Key('farm-area')));
    await tester.enterText(find.byKey(const Key('farm-area')), '12');
    await tapOn(tester, find.byKey(const Key('save-farm')));
    await waitFor(tester, find.textContaining('Soil pH:'), what: 'soil card');
    step('farm saved; dashboard: ${textsUnder(find.byKey(const Key('soil-card'))).join(' / ')}');

    // 3. soil report with map layer
    final router = container.read(routerProvider);
    await tapOn(tester, find.byKey(const Key('soil-card')));
    await waitFor(tester, find.textContaining('Likely within'));
    await tapOn(tester, find.byKey(const Key('layer-ph')));
    await reveal(tester, find.byKey(const Key('soil-heatmap')));
    step('soil report and heat layer shown');
    router.pop();
    await tester.pump(const Duration(milliseconds: 600));

    // 4. crop advice and the SHAP reasons
    await tapOn(tester, find.byKey(const Key('nav-crops')));
    await waitFor(tester, find.byKey(const Key('crop-wheat')).evaluate().isEmpty
        ? find.textContaining('Suitability:')
        : find.byKey(const Key('crop-wheat')));
    await tapOn(tester, find.byKey(const Key('crop-wheat')));
    await reveal(tester, find.textContaining(RegExp('(raised|lowered) yield by')));
    expect(find.textContaining(RegExp('(raised|lowered) yield by')), findsWidgets);
    step('why: ${tester.widget<Text>(find.textContaining(RegExp('(raised|lowered) yield by')).first).data}');
    router.pop();
    await tester.pump(const Duration(milliseconds: 600));

    // 5. planting plan
    await tapOn(tester, find.byKey(const Key('nav-plan')));
    await tapOn(tester, find.byKey(const Key('make-plan')));
    await reveal(tester, find.byType(PieChart));
    await reveal(tester, find.byKey(const Key('save-plan')));
    await tester.tap(find.byKey(const Key('save-plan')));
    await waitFor(tester, find.text('Plan saved'));
    step('plan computed and saved');

    // 6. sell: best markets, map and Pareto routes
    await tapOn(tester, find.byKey(const Key('nav-sell')));
    await tapOn(tester, find.byKey(const Key('preset-freshest')));
    await tapOn(tester, find.byKey(const Key('find-markets')));
    await reveal(tester, find.byKey(const Key('mandi-0')));
    step('best market: ${textsUnder(find.byKey(const Key('mandi-0'))).join(' / ')}');
    await tapOn(tester, find.byKey(const Key('compare-routes')));
    await reveal(tester, find.text('Route choices'));
    step('route choices shown');

    // 7. prices
    await tapOn(tester, find.byKey(const Key('nav-prices')));
    await waitFor(tester, find.byType(LineChart));
    step('price chart shown');

    expect(tester.takeException(), isNull);
    unawaited(container.read(authProvider.notifier).logout());
    await waitFor(tester, find.text('Grow smarter'));
    // close connections and let the HTTP client's idle timers run out
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(minutes: 2));
    step('done');
  }, timeout: const Timeout(Duration(minutes: 4)));
}
