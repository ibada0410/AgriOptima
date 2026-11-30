import 'dart:async';

import 'package:agrioptima/core/units.dart';
import 'package:agrioptima/features/farms/farm_screen.dart';
import 'package:agrioptima/models/models.dart';
import 'package:agrioptima/router.dart';
import 'package:agrioptima/state/providers.dart';
import 'package:agrioptima/widgets/charts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> goTo(WidgetTester tester, String tab) async {
  await tester.tap(find.byKey(Key('nav-$tab')));
  await tester.pumpAndSettle();
}

void main() {
  test('units: maunds per acre, hectares and Urdu digits', () {
    expect(tHaToMaundAcre(1), closeTo(10.117, 0.001));
    expect(areaToAcres(1, AreaUnit.hectare), closeTo(2.471, 0.001));
    expect(parseNumber('۱۲٫۵'), 12.5);
    expect(parseNumber('1,50,000'), 150000);
    expect(parseNumber('abc'), isNull);
    expect(formatMoneyShort(250000), 'Rs 2.50 lakh');
  });

  testWidgets('logged-out users see onboarding and can register', (tester) async {
    final container = await pumpApp(tester, token: null, responses: {
      ...cannedResponses(),
      'POST /auth/register': {
        'access_token': 'new-token',
        'user': {'id': 2, 'username': 'ali', 'display_name': 'Ali'},
      },
    });
    expect(find.text('Grow smarter'), findsOneWidget);
    await scrollAndTap(tester, find.byKey(const Key('welcome-register')));
    await scrollAndTap(tester, find.byKey(const Key('auth-submit')));
    expect(find.text('Please fill this in'), findsOneWidget); // validation, no request sent
    await tester.enterText(find.byKey(const Key('display-name')), 'Ali');
    await tester.enterText(find.byKey(const Key('username')), 'ali');
    await tester.enterText(find.byKey(const Key('password')), 'not-a-real-password');
    await scrollAndTap(tester, find.byKey(const Key('auth-submit')));
    expect(container.read(authProvider).loggedIn, isTrue);
    expect(find.text('Hello, Ali'), findsOneWidget);
  });

  testWidgets('wrong password shows the server message', (tester) async {
    await pumpApp(tester, token: null, responses: {
      ...cannedResponses(),
      'POST /auth/login': httpError('/auth/login', 401, 'Wrong username or password.'),
    });
    await scrollAndTap(tester, find.byKey(const Key('welcome-login')));
    await tester.enterText(find.byKey(const Key('username')), 'ali');
    await tester.enterText(find.byKey(const Key('password')), 'wrong-password');
    await scrollAndTap(tester, find.byKey(const Key('auth-submit')));
    expect(find.text('Wrong username or password.'), findsOneWidget);
  });

  testWidgets('dashboard shows farms, quick cards and the demo badge', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('demo-badge')), findsOneWidget);
    await scrollTo(tester, find.textContaining('Soil pH: 8.3'));
    await scrollTo(tester, find.text('Wheat')); // November is rabi
    await scrollTo(tester, find.textContaining('Rs 3,600'));
    await scrollTo(tester, find.text('Home field')); // the farm list follows the quick cards
    expect(find.text('Home field'), findsOneWidget);
    await tester.tap(find.byKey(const Key('demo-badge')));
    await tester.pumpAndSettle();
    expect(find.text('• Crop yields'), findsOneWidget);
  });

  testWidgets('no demo badge when the data is real', (tester) async {
    final real = {...cannedResponses()};
    for (final entry in real.entries.toList()) {
      final value = entry.value;
      if (value is Map && value['synthetic'] is Map) {
        real[entry.key] = {...value, 'synthetic': {'soil': false, 'yields': false}};
      }
    }
    await pumpApp(tester, responses: real);
    expect(find.byKey(const Key('demo-badge')), findsNothing);
  });

  testWidgets('empty state when there is no farm', (tester) async {
    await pumpApp(tester, responses: {...cannedResponses(), 'GET /farms': <Object>[]});
    expect(find.text('No farm yet'), findsOneWidget);
    expect(find.byKey(const Key('add-first-farm')), findsOneWidget);
  });

  testWidgets('error state with retry when offline without saved data', (tester) async {
    await pumpApp(tester, responses: {'GET /farms': offline('/farms')});
    expect(find.textContaining('Cannot reach the server'), findsWidgets);
    expect(find.text('Try again'), findsWidgets);
  });

  testWidgets('farm form validates, then saves the pinned location', (tester) async {
    final calls = <(String, Object?)>[];
    await pumpApp(tester, calls: calls, responses: {
      ...cannedResponses(),
      'GET /farms': <Object>[],
      'POST /farms': farmJson,
    });
    await tester.tap(find.byKey(const Key('add-first-farm')));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.byKey(const Key('save-farm')));
    expect(find.text('Please put a pin on your field'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 800));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byKey(const Key('farm-map'))));
    await tester.pump(const Duration(milliseconds: 500)); // double-tap window
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('farm-name')));
    await tester.enterText(find.byKey(const Key('farm-name')), 'North field');
    await scrollTo(tester, find.byKey(const Key('farm-area')));
    await tester.enterText(find.byKey(const Key('farm-area')), '7.5');
    await scrollAndTap(tester, find.byKey(const Key('save-farm')));
    final body = calls.firstWhere((c) => c.$1 == 'POST /farms').$2! as Map;
    expect(body['name'], 'North field');
    expect(body['acreage'], 7.5);
    expect(body['lat'], closeTo(30.9, 0.5));
    expect(find.byType(FarmScreen), findsNothing);
  });

  testWidgets('tapping the farm map again moves the pin', (tester) async {
    await pumpApp(tester, responses: {...cannedResponses(), 'GET /farms': <Object>[]});
    await tester.tap(find.byKey(const Key('add-first-farm')));
    await tester.pumpAndSettle();
    final coordinates = find.textContaining(RegExp(r'^-?\d+\.\d{4}, -?\d+\.\d{4}$'));
    Future<String> tapMap(Offset offset) async {
      await tester.tapAt(tester.getCenter(find.byKey(const Key('farm-map'))) + offset);
      await tester.pump(const Duration(milliseconds: 500)); // double-tap window
      await tester.pumpAndSettle();
      return tester.widget<Text>(coordinates).data!;
    }

    final first = await tapMap(Offset.zero);
    final second = await tapMap(const Offset(-60, 50));
    final third = await tapMap(const Offset(70, -40));
    expect({first, second, third}, hasLength(3));
  });

  testWidgets('soil report shows gauges, interpretation and the map layer', (tester) async {
    await pumpApp(tester, responses: {
      ...cannedResponses(),
      'GET /soil/grid': {
        'lat_step': 1.0,
        'lon_step': 1.0,
        'cells': [
          for (var i = 0; i < 4; i++)
            {'lat': 30.0 + i, 'lon': 72.0 + i, 'ph': 8.0 + i / 10, 'nitrogen_pct': 0.04,
              'moisture_pct': 20.0, 'inside_sampled_area': true},
        ],
        'synthetic': {'soil': true},
      },
    });
    await scrollAndTap(tester, find.byKey(const Key('soil-card')));
    expect(find.text('Slightly alkaline, typical for Punjab.'), findsOneWidget);
    expect(find.textContaining('±'), findsWidgets);
    await scrollAndTap(tester, find.byKey(const Key('layer-ph')));
    await scrollTo(tester, find.byKey(const Key('soil-heatmap')));
    expect(find.byKey(const Key('soil-heatmap')), findsOneWidget);
  });

  testWidgets('crop ranking opens the yield range and the SHAP reasons', (tester) async {
    await pumpApp(tester);
    await goTo(tester, 'crops');
    expect(find.text('Cotton (phutti)'), findsWidgets);
    expect(find.textContaining('maund/acre'), findsWidgets);
    await scrollAndTap(tester, find.byKey(const Key('crop-wheat')));
    expect(find.byType(BarChart), findsOneWidget);
    // -0.2 t/ha is shown in maunds per acre (the default unit)
    await scrollTo(tester, find.text('Late-season heat lowered yield by 2.0 maund/acre'));
  });

  testWidgets('planting plan shows the donut, profit band and limits', (tester) async {
    final calls = <(String, Object?)>[];
    await pumpApp(tester, calls: calls);
    await goTo(tester, 'plan');
    await tester.enterText(find.byKey(const Key('plan-budget')), '500000');
    await scrollAndTap(tester, find.byKey(const Key('make-plan')));
    await scrollTo(tester, find.byType(PieChart));
    await scrollTo(tester, find.text('Your money limits this plan.'));
    expect(find.textContaining('Each extra Rs 1,000'), findsOneWidget);
    final body = calls.firstWhere((c) => c.$1 == 'POST /allocation/optimize').$2! as Map;
    expect(body['capital_pkr'], 500000);
    expect(body['season'], 'rabi');
    expect(body['water_m3'], closeTo(12 * 35 * m3PerAcreInch, 1));
    await scrollAndTap(tester, find.byKey(const Key('save-plan')));
    expect(find.text('Plan saved'), findsOneWidget);
  });

  testWidgets('selling shows three markets, the route and its alternatives', (tester) async {
    final calls = <(String, Object?)>[];
    await pumpApp(tester, calls: calls);
    await goTo(tester, 'sell');
    await scrollAndTap(tester, find.byKey(const Key('preset-freshest')));
    await scrollAndTap(tester, find.byKey(const Key('find-markets')));
    final body = calls.lastWhere((c) => c.$1 == 'POST /logistics/recommend-mandi').$2! as Map;
    expect(body['quantity_kg'], 2000); // 50 maunds
    expect((body['weights'] as Map)['delta'], 1);
    await scrollTo(tester, find.textContaining('1. Sabzi Mandi Faisalabad'));
    await scrollTo(tester, find.textContaining('3. Sabzi Mandi Okara'));
    await scrollTo(tester, find.text('2 h 30 min'));
    expect(find.text('2.50%'), findsOneWidget);
    await scrollAndTap(tester, find.byKey(const Key('compare-routes')));
    await scrollTo(tester, find.text('Shortest · Freshest'));
  });

  testWidgets('prices screen draws the history chart', (tester) async {
    await pumpApp(tester);
    await goTo(tester, 'prices');
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('Akbari Mandi'), findsWidgets);
  });

  testWidgets('price chart: one day gets one date label; close days are told apart', (tester) async {
    Future<void> show(List<String> dates) => tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: PriceChart(points: [
              for (final (i, date) in dates.indexed)
                PricePoint.fromJson({'date': date, 'price_pkr_per_40kg': 5600.0 + i * 20}),
            ]),
          ),
        ));
    await show(['2026-11-29']);
    expect(find.text('29 Nov 2026'), findsOneWidget);
    await show(['2026-11-08', '2026-11-29']);
    await tester.pumpAndSettle();
    expect(find.text('8 Nov'), findsOneWidget);
    expect(find.text('29 Nov'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Urdu switches the layout to right-to-left', (tester) async {
    await pumpApp(tester, prefs: {'language': 'ur'});
    await scrollTo(tester, find.text('میرے کھیت'));
    expect(find.text('میرے کھیت'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('میرے کھیت'))), TextDirection.rtl);
    for (final tab in ['crops', 'plan', 'sell', 'prices']) {
      await goTo(tester, tab);
      expect(tester.takeException(), isNull, reason: '$tab overflowed or failed in Urdu');
    }
  });

  testWidgets('settings change units and log out', (tester) async {
    final container = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.byKey(const Key('yield-t/ha')));
    expect(container.read(settingsProvider).yieldUnit, YieldUnit.tonnePerHectare);
    await scrollAndTap(tester, find.byKey(const Key('logout')));
    expect(container.read(authProvider).loggedIn, isFalse);
    expect(find.text('Grow smarter'), findsOneWidget);
  });

  testWidgets('digital mandi: a bid below the minimum is refused, a good one is sent', (tester) async {
    final calls = <(String, Object?)>[];
    await pumpApp(tester, calls: calls);
    await scrollAndTap(tester, find.byKey(const Key('open-mandi')));
    expect(find.byKey(const Key('practice-notice')), findsOneWidget);
    await scrollAndTap(tester, find.byKey(const Key('listing-7')));
    await scrollTo(tester, find.byKey(const Key('bid-price')));
    await tester.enterText(find.byKey(const Key('bid-price')), '3900');
    await scrollAndTap(tester, find.byKey(const Key('place-bid')));
    expect(find.text('At least Rs 3,910'), findsWidgets);
    expect(calls.where((c) => c.$1.endsWith('/bids')), isEmpty);
    await tester.enterText(find.byKey(const Key('bid-price')), '3950');
    await scrollAndTap(tester, find.byKey(const Key('place-bid')));
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();
    final sent = calls.singleWhere((c) => c.$1 == 'POST /auction/listings/7/bids');
    expect(sent.$2, {'price_pkr_per_40kg': 3950.0});
  });

  testWidgets('digital mandi: deal steps ask first; new lot is sent in kilograms', (tester) async {
    final calls = <(String, Object?)>[];
    await pumpApp(tester, calls: calls);
    await scrollAndTap(tester, find.byKey(const Key('open-mandi')));
    await tester.ensureVisible(find.byKey(const Key('mandi-tab-3'))); // tabs scroll sideways
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mandi-tab-3')));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.byKey(const Key('deal-3-fund')));
    expect(calls.where((c) => c.$1.endsWith('/actions')), isEmpty);
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();
    expect(calls.singleWhere((c) => c.$1 == 'POST /escrow/3/actions').$2, {'action': 'fund'});
    await tester.tap(find.byKey(const Key('new-listing')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('lot-quantity')));
    await tester.enterText(find.byKey(const Key('lot-quantity')), '100');
    await scrollTo(tester, find.byKey(const Key('lot-reserve')));
    await tester.enterText(find.byKey(const Key('lot-reserve')), '3800');
    await scrollAndTap(tester, find.byKey(const Key('publish-lot')));
    final lot = calls.singleWhere((c) => c.$1 == 'POST /auction/listings').$2! as Map;
    expect(lot['quantity_kg'], 4000);
    expect(lot['district'], 'Faisalabad');
  });

  testWidgets('small phone, large Urdu text: results and detail screens do not overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // any layout exception fails the test, with the offending widget in the report
    final container = await pumpApp(tester, size: const Size(340, 640), prefs: {'language': 'ur'}, responses: {
      ...cannedResponses(),
      'GET /soil/grid': {
        'lat_step': 1.0,
        'lon_step': 1.0,
        'cells': [
          {'lat': 30.0, 'lon': 72.0, 'ph': 8.0, 'nitrogen_pct': 0.04, 'moisture_pct': 20.0,
            'inside_sampled_area': true},
        ],
      },
    });
    await goTo(tester, 'plan');
    await scrollAndTap(tester, find.byKey(const Key('make-plan')));
    await scrollTo(tester, find.byKey(const Key('save-plan')));
    await goTo(tester, 'sell');
    await scrollAndTap(tester, find.byKey(const Key('advanced')));
    await scrollAndTap(tester, find.byKey(const Key('find-markets')));
    await scrollAndTap(tester, find.byKey(const Key('compare-routes')));
    final router = container.read(routerProvider);
    for (final path in ['/crop/wheat', '/soil', '/farm', '/settings', '/mandi', '/mandi/new',
        '/mandi/listing/7']) {
      unawaited(router.push(path));
      await tester.pumpAndSettle();
      // scroll through the whole page so every widget is laid out
      for (var i = 0; i < 8; i++) {
        await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, -450), warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      router.pop();
      await tester.pumpAndSettle();
    }
    unawaited(container.read(authProvider.notifier).logout()); // shows the welcome screen
    await tester.pumpAndSettle();
  });

  testWidgets('small phone, large text: main screens do not overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, size: const Size(340, 640), prefs: {'language': 'ur'});
    expect(tester.takeException(), isNull);
    for (final tab in ['crops', 'plan', 'sell', 'prices']) {
      await goTo(tester, tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
