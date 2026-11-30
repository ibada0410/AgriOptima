/// Test support: a mocked Dio with canned API answers and an app harness.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:agrioptima/app.dart';
import 'package:agrioptima/core/storage.dart';
import 'package:agrioptima/data/repository.dart';
import 'package:agrioptima/state/providers.dart';
import 'package:agrioptima/widgets/map.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockDio extends Mock implements Dio {}

/// A 1x1 transparent PNG so map tiles never hit the network.
final Uint8List _pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class BlankTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) => MemoryImage(_pixel);
}

const synthetic = {'weather': true, 'yields': true, 'soil': true, 'prices': true};

const farmJson = {
  'id': 1,
  'name': 'Home field',
  'lat': 31.4,
  'lon': 73.2,
  'acreage': 12.0,
  'nearest_district': 'Faisalabad',
};

const _band = {'low': 2.8, 'median': 3.4, 'high': 3.7};

Map<String, dynamic> _route(double km, List<String> bestFor) => {
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          [73.2, 31.4],
          [73.5, 31.5],
          [74.317, 31.597],
        ],
      },
      'distance_km': km,
      'duration_h': 2.5,
      'eta': '2026-11-29T08:30',
      'rough_km': 20.0,
      'avg_roughness': 0.15,
      'value_lost_pct': 2.5,
      'decay_pct': 2.5,
      'transport_cost_pkr': 18000,
      'weighted_cost': 100.0,
      'best_for': bestFor,
    };

Map<String, dynamic> listingJson() => {
      'id': 7, 'crop': 'wheat', 'quantity_kg': 4000.0, 'reserve_pkr_per_40kg': 3800.0,
      'district': 'Faisalabad', 'note': 'Cleaned', 'status': 'open', 'seller': 'Seller Sana', 'mine': false,
      'best_bid_pkr_per_40kg': 3900.0, 'minimum_next_bid_pkr_per_40kg': 3910.0, 'bid_count': 1,
      'bids': [
        {'price_pkr_per_40kg': 3900.0, 'bidder': null, 'mine': false, 'created_at': '2026-11-29T05:00:00Z'},
      ],
      'escrow_id': null, 'ends_at': '2026-12-01T05:00:00Z', 'created_at': '2026-11-29T05:00:00Z',
    };

/// Canned answers by "METHOD /path".
Map<String, Object> cannedResponses() => {
      'GET /health': {'status': 'ok', 'api_version': '1.0.0', 'missing': <String>[], 'synthetic': synthetic},
      'GET /farms': [farmJson],
      'GET /soil': {
        'nearest_district': 'Faisalabad',
        'values': {
          'ph': {'value': 8.3, 'std': 0.1, 'unit': '', 'category': 'slightly_alkaline', 'interpretation': 'x'},
          'nitrogen_pct': {'value': 0.045, 'std': 0.002, 'unit': '%', 'category': 'medium', 'interpretation': 'x'},
          'moisture_pct': {'value': 21.0, 'std': 1.0, 'unit': '%', 'category': 'moderate', 'interpretation': 'x'},
        },
        'outside_sampled_area': false,
        'nearest_sample_km': 14.0,
        'warnings': <String>[],
        'synthetic': {'soil': true},
      },
      'GET /suitability': {
        'district': 'Faisalabad',
        'forecast_year': 2023,
        'warnings': <String>[],
        'crops': [
          {'crop': 'cotton', 'rank': 1, 'suitability_index': 1.06, 'rating': 'good', 'season': 'kharif',
            'yield_t_ha': {'low': 0.7, 'median': 0.82, 'high': 0.88}},
          {'crop': 'wheat', 'rank': 2, 'suitability_index': 1.02, 'rating': 'typical', 'season': 'rabi',
            'yield_t_ha': _band},
          {'crop': 'sugarcane', 'rank': 3, 'suitability_index': 0.95, 'rating': 'weak', 'season': 'kharif',
            'yield_t_ha': {'low': 57.0, 'median': 66.0, 'high': 72.0}},
        ],
        'synthetic': synthetic,
      },
      'POST /yield/predict': {
        'crop': 'wheat',
        'district': 'Faisalabad',
        'year': 2023,
        'low': 2.8,
        'median': 3.4,
        'high': 3.7,
        'point': 3.39,
        'point_model': 'xgboost',
        'drivers': [
          {'feature': 'tmax_late', 'label': 'late-season heat', 'unit': '°C', 'value': 34.0,
            'contribution_t_ha': -0.2, 'text': 'x'},
          {'feature': 'lag1', 'label': 'last yield', 'unit': 't/ha', 'value': 3.9,
            'contribution_t_ha': 0.11, 'text': 'x'},
        ],
        'feature_source': {'climate': 'latest season', 'soil': 'kriging', 'lags': 'history'},
        'warnings': <String>[],
        'synthetic': synthetic,
      },
      'GET /market/prices': {
        'crop': 'wheat',
        'series': [
          {'mandi': 'Akbari Mandi', 'district': 'Lahore', 'points': [
            {'date': '2026-11-16', 'price_pkr_per_40kg': 3500.0},
            {'date': '2026-11-23', 'price_pkr_per_40kg': 3600.0},
          ]},
        ],
        'latest': [
          {'mandi': 'Akbari Mandi', 'district': 'Lahore', 'date': '2026-11-23', 'price_pkr_per_40kg': 3600.0},
        ],
        'synthetic': {'prices': true},
      },
      'POST /allocation/optimize': {
        'status': 'optimal',
        'message': '',
        'season': 'rabi',
        'district': 'Faisalabad',
        'allocation': [
          {'crop': 'wheat', 'acres': 8.0, 'share': 0.67, 'cost_pkr': 480000, 'water_m3': 17800,
            'expected_profit': 550000, 'yield_source': 'model'},
        ],
        'totals': {'acres_used': 8.0, 'acres_idle': 4.0, 'capital_used_pkr': 480000, 'water_used_m3': 17800,
          'expected_profit_pkr': 550000, 'profit_low_pkr': 390000, 'profit_median_pkr': 550000,
          'profit_high_pkr': 650000},
        'constraints': [
          {'name': 'capital', 'kind': 'capital', 'crop': null, 'limit': 500000, 'used': 480000,
            'binding': true, 'shadow_price': 1.15},
          {'name': 'land', 'kind': 'land', 'crop': null, 'limit': 12, 'used': 8, 'binding': false,
            'shadow_price': 0.0},
        ],
        'notes': <String>[],
        'assumptions': ['Costs are assumed.'],
        'synthetic': synthetic,
      },
      'POST /logistics/recommend-mandi': {
        'crop': 'tomato',
        'quantity_kg': 2000.0,
        'temperature_c': 20.0,
        'assumptions': <String>[],
        'recommendations': [
          for (final (i, name) in ['Sabzi Mandi Faisalabad', 'Akbari Mandi', 'Sabzi Mandi Okara'].indexed)
            {
              'mandi': name,
              'district': 'Faisalabad',
              'lat': 31.597,
              'lon': 74.317,
              'price_pkr_per_40kg': 3000.0 - i * 100,
              'price_date': '2026-11-23',
              'gross_value_pkr': 150000.0,
              'spoilage_loss_pkr': 3000.0,
              'transport_cost_pkr': 18000.0,
              'net_revenue_pkr': 129000.0 - i * 5000,
              'route': _route(140.0 + i, const []),
            },
        ],
        'synthetic': {'prices': true, 'road_graph': false},
      },
      'POST /logistics/route': {
        'algorithm': 'pareto',
        'routes': [_route(140, const ['fastest']), _route(131, const ['shortest', 'freshest'])],
        'synthetic': {'road_graph': false},
      },
      'POST /plans': {'id': 1},
      'GET /auction/listings': [listingJson()],
      'GET /auction/listings/7': listingJson(),
      'POST /auction/listings/7/bids': listingJson(),
      'POST /auction/listings': listingJson(),
      'GET /escrow': [
        {'id': 3, 'listing_id': 7, 'crop': 'wheat', 'quantity_kg': 4000.0, 'amount_pkr': 400000.0,
          'status': 'awaiting_payment', 'role': 'buyer', 'counterparty': 'Seller Sana',
          'actions': ['fund', 'cancel'], 'events': <Object>[], 'simulated': true,
          'notice': 'Practice only: no money is held or moved.', 'updated_at': '2026-11-29T05:00:00Z'},
      ],
      'POST /escrow/3/actions': {'id': 3},
    };

RequestOptions _options(String path) => RequestOptions(path: path);

DioException offline(String path) =>
    DioException(requestOptions: _options(path), type: DioExceptionType.connectionError);

DioException httpError(String path, int status, [String message = 'nope']) => DioException(
      requestOptions: _options(path),
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: _options(path),
        statusCode: status,
        data: {'error': {'code': 'x', 'message': message}},
      ),
    );

/// A MockDio answering from [responses]; a DioException value is thrown instead.
MockDio fakeDio(Map<String, Object> responses, {List<(String, Object?)>? calls}) {
  final dio = MockDio();
  when(() => dio.options).thenReturn(BaseOptions(baseUrl: 'http://test/api/v1'));
  when(() => dio.request<dynamic>(any(),
      data: any(named: 'data'),
      queryParameters: any(named: 'queryParameters'),
      options: any(named: 'options'))).thenAnswer((invocation) async {
    final path = invocation.positionalArguments.first as String;
    final options = invocation.namedArguments[#options] as Options;
    final key = '${options.method} $path';
    calls?.add((key, invocation.namedArguments[#data]));
    final value = responses[key];
    if (value == null) throw httpError(path, 404, 'no canned answer for $key');
    if (value is DioException) throw value;
    // a JSON round trip gives the same types a real response would have
    return Response<dynamic>(
        requestOptions: _options(path), statusCode: 200, data: jsonDecode(jsonEncode(value)));
  });
  return dio;
}

Future<SharedPreferences> testPrefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// Pumps the whole app with a fake API, logged in unless [token] is null.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object>? responses,
  String? token = 'test-token',
  Map<String, Object> prefs = const {},
  List<(String, Object?)>? calls,
  Size size = const Size(420, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shared = await testPrefs(prefs);
  final dio = fakeDio(responses ?? cannedResponses(), calls: calls);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      sharedPrefsProvider.overrideWithValue(shared),
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(token)),
      initialTokenProvider.overrideWithValue(token),
      tileProviderProvider.overrideWithValue(BlankTiles.new),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 9)),
      repositoryProvider.overrideWith((ref) => AgriRepository(dio, ref.watch(responseCacheProvider),
          onSynthetic: (flags) => ref.read(demoFlagsProvider.notifier).merge(flags))),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const AgriOptimaApp()));
  await tester.pumpAndSettle();
  return container;
}

/// Scrolls the page until [finder] is visible, then taps it.
Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  // Drag in the page margin so that a map under the finger does not take the gesture.
  final middle = tester.view.physicalSize.height / tester.view.devicePixelRatio / 2;
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.dragFrom(Offset(6, middle), const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
}
