import 'package:agrioptima/core/api_client.dart';
import 'package:agrioptima/core/storage.dart';
import 'package:agrioptima/data/repository.dart';
import 'package:agrioptima/models/models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late ResponseCache cache;
  late List<(String, Object?)> calls;
  late List<Map<String, bool>> flags;
  var now = DateTime(2026, 11, 29, 8);

  AgriRepository repo(Map<String, Object> responses) =>
      AgriRepository(fakeDio(responses, calls: calls), cache, clock: () => now, onSynthetic: flags.add);

  setUp(() async {
    cache = ResponseCache(await testPrefs());
    calls = [];
    flags = [];
    now = DateTime(2026, 11, 29, 8);
  });

  test('parses a soil report and reports synthetic flags', () async {
    final result = await repo(cannedResponses()).soil(31.4, 73.2);
    expect(result.fromCache, isFalse);
    expect(result.data.values['ph']!.category, 'slightly_alkaline');
    expect(flags.single, {'soil': true});
  });

  test('falls back to the saved answer when offline, keeping its time and flags', () async {
    await repo(cannedResponses()).soil(31.4, 73.2);
    final savedAt = now;
    now = now.add(const Duration(hours: 5));
    flags.clear();
    final result = await repo({'GET /soil': offline('/soil')}).soil(31.4, 73.2);
    expect(result.fromCache, isTrue);
    expect(result.updatedAt, savedAt);
    expect(flags.single['soil'], isTrue);
  });

  test('uses the cache for server errors too', () async {
    await repo(cannedResponses()).farms();
    final result = await repo({'GET /farms': httpError('/farms', 503)}).farms();
    expect(result.fromCache, isTrue);
    expect(result.data.single.name, 'Home field');
  });

  test('offline without a saved answer is an offline error', () async {
    await expectLater(
      repo({'GET /soil': offline('/soil')}).soil(31.4, 73.2),
      throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.offline)),
    );
  });

  test('validation errors are never hidden behind old data', () async {
    await repo(cannedResponses()).soil(31.4, 73.2);
    await expectLater(
      repo({'GET /soil': httpError('/soil', 422, 'outside Punjab')}).soil(31.4, 73.2),
      throwsA(isA<ApiException>()
          .having((e) => e.kind, 'kind', ApiErrorKind.validation)
          .having((e) => e.message, 'message', 'outside Punjab')),
    );
  });

  test('cache is separate for different parameters', () async {
    await repo(cannedResponses()).soil(31.4, 73.2);
    await expectLater(repo({'GET /soil': offline('/soil')}).soil(30.0, 71.0), throwsA(isA<ApiException>()));
  });

  test('sends the allocation request the API expects', () async {
    final plan = await repo(cannedResponses()).optimise(const AllocationInput(
        lat: 31.4, lon: 73.2, season: 'rabi', totalAcres: 12, capitalPkr: 500000, waterM3: 40000,
        riskAversion: 0.3));
    expect(plan.data.status, 'optimal');
    expect(plan.data.constraints.first.shadowPrice, 1.15);
    final (key, body) = calls.single;
    expect(key, 'POST /allocation/optimize');
    expect((body! as Map)['total_acres'], 12);
    expect((body as Map)['risk_aversion'], 0.3);
  });

  test('sends route weights with a mandi search', () async {
    final result = await repo(cannedResponses()).recommend(
        lat: 31.4, lon: 73.2, crop: 'tomato', quantityKg: 2000,
        weights: const RouteWeights(alpha: 0, beta: 0.001, gamma: 0, delta: 1));
    expect(result.data.recommendations, hasLength(3));
    final body = calls.single.$2! as Map;
    expect(body['weights'], {'alpha': 0.0, 'beta': 0.001, 'gamma': 0.0, 'delta': 1.0});
    expect(body['origin'], {'lat': 31.4, 'lon': 73.2});
  });

  test('login parses the session', () async {
    final session = await repo({
      'POST /auth/login': {'access_token': 'abc', 'user': {'id': 1, 'username': 'u', 'display_name': 'U'}},
    }).login('u', 'not-a-real-password');
    expect(session.accessToken, 'abc');
    expect(session.user.displayName, 'U');
  });

  test('saving a farm updates when an id is given', () async {
    final r = repo({'POST /farms': farmJson, 'PUT /farms/1': farmJson});
    await r.saveFarm(name: 'a', lat: 31, lon: 73, acreage: 1);
    await r.saveFarm(id: 1, name: 'a', lat: 31, lon: 73, acreage: 1);
    expect(calls.map((c) => c.$1), ['POST /farms', 'PUT /farms/1']);
  });

  test('cache keeps only the newest entries and can be cleared', () async {
    final small = ResponseCache(await testPrefs(), maxEntries: 2);
    for (final key in ['a', 'b', 'c']) {
      await small.write(key, {'k': key}, now);
    }
    expect(small.read('a'), isNull);
    expect(small.read('c')!.data, {'k': 'c'});
    await small.clear();
    expect(small.read('c'), isNull);
  });

  test('interceptor adds the token and logs out only for expired sessions', () {
    var loggedOut = 0;
    final interceptor = ApiInterceptor(token: () => 'abc', onUnauthorized: () => loggedOut++);
    final farms = RequestOptions(path: '/farms');
    interceptor.onRequest(farms, RequestInterceptorHandler());
    expect(farms.headers['Authorization'], 'Bearer abc');
    final login = RequestOptions(path: '/auth/login');
    interceptor.onRequest(login, RequestInterceptorHandler());
    expect(login.headers.containsKey('Authorization'), isFalse);
    for (final path in ['/auth/login', '/farms']) {
      final handler = _SwallowingHandler();
      interceptor.onError(httpError(path, 401), handler);
    }
    expect(loggedOut, 1);
  });

  test('base URL is normalised', () {
    expect(normaliseBaseUrl(' 192.168.1.5:8000/ '), 'http://192.168.1.5:8000');
    expect(normaliseBaseUrl('https://api.example.org'), 'https://api.example.org');
    expect(normaliseBaseUrl(''), '');
  });
}

class _SwallowingHandler extends ErrorInterceptorHandler {
  @override
  void next(DioException error) {}
}
