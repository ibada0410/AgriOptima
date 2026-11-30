/// All API access. Read requests fall back to the last saved answer when offline.
library;

import 'dart:convert';

import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../core/storage.dart';
import '../models/auction.dart';
import '../models/models.dart';

/// A result plus where it came from.
class Cached<T> {
  const Cached(this.data, this.updatedAt, {this.fromCache = false});
  final T data;
  final DateTime updatedAt;
  final bool fromCache;
}

class AllocationInput {
  const AllocationInput({
    required this.lat,
    required this.lon,
    required this.season,
    required this.totalAcres,
    required this.capitalPkr,
    required this.waterM3,
    required this.riskAversion,
    this.maxCropShare = 0.6,
    this.includeVegetables = false,
  });

  final double lat, lon, totalAcres, capitalPkr, waterM3, riskAversion, maxCropShare;
  final String season;
  final bool includeVegetables;

  Json toJson() => {
    'lat': lat,
    'lon': lon,
    'season': season,
    'total_acres': totalAcres,
    'capital_pkr': capitalPkr,
    'water_m3': waterM3,
    'risk_aversion': riskAversion,
    'max_crop_share': maxCropShare,
    'include_vegetables': includeVegetables,
  };
}

class AgriRepository {
  AgriRepository(this._dio, this._cache, {DateTime Function()? clock, this.onSynthetic}) : _now = clock ?? DateTime.now;

  final Dio _dio;
  final ResponseCache _cache;
  final DateTime Function() _now;

  /// Told which inputs are synthetic, for fresh and for saved answers alike.
  final void Function(Map<String, bool> flags)? onSynthetic;

  dynamic _report(dynamic data) {
    if (data is Map && data['synthetic'] is Map) {
      onSynthetic?.call({for (final e in (data['synthetic'] as Map).entries) e.key.toString(): e.value == true});
    }
    return data;
  }

  Future<dynamic> _send(String method, String path, {Json? query, Object? body}) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        queryParameters: query,
        data: body,
        options: Options(method: method),
      );
      return _report(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Cached<T>> _cached<T>(
    String method,
    String path,
    T Function(dynamic) parse, {
    Json? query,
    Object? body,
  }) async {
    // saved answers contain text, so they are kept per language
    final key =
        '${_dio.options.baseUrl}|${_dio.options.headers['Accept-Language']}|'
        '$method $path ${jsonEncode(query)} ${jsonEncode(body)}';
    try {
      final data = await _send(method, path, query: query, body: body);
      final parsed = parse(data);
      await _cache.write(key, data, _now());
      return Cached(parsed, _now());
    } on ApiException catch (e) {
      final saved = e.isTransient ? _cache.read(key) : null;
      if (saved == null) rethrow;
      return Cached(parse(_report(saved.data)), saved.savedAt, fromCache: true);
    }
  }

  static List<T> _list<T>(dynamic data, T Function(Json) parse) => [
    for (final item in data as List) parse(item as Json),
  ];

  // ---------- account ----------

  Future<AuthSession> login(String username, String password) async => AuthSession.fromJson(
    await _send('POST', '/auth/login', body: {'username': username, 'password': password}) as Json,
  );

  Future<AuthSession> register(String username, String password, String displayName) async => AuthSession.fromJson(
    await _send(
      'POST',
      '/auth/register',
      body: {'username': username, 'password': password, 'display_name': displayName},
    ) as Json,
  );

  // ---------- lookup ----------

  Future<Health> health() async => Health.fromJson(await _send('GET', '/health') as Json);

  Future<Cached<List<CropInfo>>> crops() => _cached('GET', '/meta/crops', (d) => _list(d, CropInfo.fromJson));

  Future<Cached<List<MandiInfo>>> mandis() => _cached('GET', '/meta/mandis', (d) => _list(d, MandiInfo.fromJson));

  // ---------- farms ----------

  Future<Cached<List<Farm>>> farms() => _cached('GET', '/farms', (d) => _list(d, Farm.fromJson));

  Future<Farm> saveFarm({
    int? id,
    required String name,
    required double lat,
    required double lon,
    required double acreage,
  }) async {
    final body = {'name': name, 'lat': lat, 'lon': lon, 'acreage': acreage};
    final data = id == null ? await _send('POST', '/farms', body: body) : await _send('PUT', '/farms/$id', body: body);
    return Farm.fromJson(data as Json);
  }

  Future<void> deleteFarm(int id) => _send('DELETE', '/farms/$id');

  Future<void> savePlan(String title, int? farmId, Json payload) =>
      _send('POST', '/plans', body: {'title': title, 'farm_id': farmId, 'payload': payload});

  // ---------- digital mandi (never cached) ----------

  Future<List<AuctionListing>> listings(String scope) async =>
      _list(await _send('GET', '/auction/listings', query: {'scope': scope}), AuctionListing.fromJson);

  Future<AuctionListing> listing(int id) async =>
      AuctionListing.fromJson(await _send('GET', '/auction/listings/$id') as Json);

  Future<void> createListing({
    required String crop,
    required double quantityKg,
    required double reserve,
    required String district,
    required String note,
    required int hours,
  }) => _send(
    'POST',
    '/auction/listings',
    body: {
      'crop': crop,
      'quantity_kg': quantityKg,
      'reserve_pkr_per_40kg': reserve,
      'district': district,
      'note': note,
      'duration_hours': hours,
    },
  );

  Future<void> placeBid(int id, double price) =>
      _send('POST', '/auction/listings/$id/bids', body: {'price_pkr_per_40kg': price});

  Future<void> acceptBid(int id) => _send('POST', '/auction/listings/$id/accept');

  Future<void> cancelListing(int id) => _send('POST', '/auction/listings/$id/cancel');

  Future<List<EscrowDeal>> deals() async => _list(await _send('GET', '/escrow'), EscrowDeal.fromJson);

  Future<void> dealAction(int id, String action) => _send('POST', '/escrow/$id/actions', body: {'action': action});

  // ---------- agronomy ----------

  Future<Cached<SoilReport>> soil(double lat, double lon) =>
      _cached('GET', '/soil', (d) => SoilReport.fromJson(d as Json), query: {'lat': lat, 'lon': lon});

  Future<Cached<SoilGrid>> soilGrid({String? crop, int res = 18}) =>
      _cached('GET', '/soil/grid', (d) => SoilGrid.fromJson(d as Json), query: {'res': res, 'crop': ?crop});

  Future<Cached<Suitability>> suitability(double lat, double lon) =>
      _cached('GET', '/suitability', (d) => Suitability.fromJson(d as Json), query: {'lat': lat, 'lon': lon});

  Future<Cached<YieldForecast>> forecast(String crop, double lat, double lon) => _cached(
    'POST',
    '/yield/predict',
    (d) => YieldForecast.fromJson(d as Json),
    body: {'crop': crop, 'lat': lat, 'lon': lon},
  );

  Future<Cached<AllocationPlan>> optimise(AllocationInput input) =>
      _cached('POST', '/allocation/optimize', (d) => AllocationPlan.fromJson(d as Json), body: input.toJson());

  // ---------- logistics and market ----------

  Future<Cached<Recommendation>> recommend({
    required double lat,
    required double lon,
    required String crop,
    required double quantityKg,
    required RouteWeights weights,
  }) => _cached(
    'POST',
    '/logistics/recommend-mandi',
    (d) => Recommendation.fromJson(d as Json),
    body: {
      'origin': {'lat': lat, 'lon': lon},
      'crop': crop,
      'quantity_kg': quantityKg,
      'weights': weights.toJson(),
    },
  );

  Future<Cached<RouteResult>> routeOptions({
    required double lat,
    required double lon,
    required String mandi,
    required String crop,
    required double quantityKg,
  }) => _cached(
    'POST',
    '/logistics/route',
    (d) => RouteResult.fromJson(d as Json),
    body: {
      'origin': {'lat': lat, 'lon': lon},
      'destination_mandi': mandi,
      'crop': crop,
      'quantity_kg': quantityKg,
      'algorithm': 'pareto',
    },
  );

  Future<Cached<MarketPrices>> prices(String crop, {String? mandi, int days = 180}) => _cached(
    'GET',
    '/market/prices',
    (d) => MarketPrices.fromJson(d as Json),
    query: {'crop': crop, 'days': days, 'mandi': ?mandi},
  );
}
