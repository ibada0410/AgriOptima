/// Riverpod providers: settings, session, API access and screen data.
library;

import 'package:flutter/material.dart' show ThemeMode, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../core/config.dart';
import '../core/storage.dart';
import '../core/units.dart';
import '../data/repository.dart';
import '../models/auction.dart';
import '../models/models.dart';

// ---------- overridden in main() and tests ----------

final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('override in main'));
final tokenStoreProvider = Provider<TokenStore>((ref) => const SecureTokenStore());
final initialTokenProvider = Provider<String?>((ref) => null);

// ---------- settings ----------

class AppSettings {
  const AppSettings({
    required this.apiBaseUrl,
    this.languageCode,
    this.areaUnit = AreaUnit.acre,
    this.yieldUnit = YieldUnit.maundPerAcre,
    this.themeMode = ThemeMode.system,
  });

  final String apiBaseUrl;
  final String? languageCode; // null = follow the phone
  final AreaUnit areaUnit;
  final YieldUnit yieldUnit;
  final ThemeMode themeMode;
}

class SettingsController extends Notifier<AppSettings> {
  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPrefsProvider);
    T pick<T extends Enum>(List<T> values, String key, T fallback) =>
        values.where((v) => v.name == prefs.getString(key)).firstOrNull ?? fallback;
    return AppSettings(
      apiBaseUrl: prefs.getString('api_url') ?? defaultApiBaseUrl,
      languageCode: prefs.getString('language'),
      areaUnit: pick(AreaUnit.values, 'area_unit', AreaUnit.acre),
      yieldUnit: pick(YieldUnit.values, 'yield_unit', YieldUnit.maundPerAcre),
      themeMode: pick(ThemeMode.values, 'theme', ThemeMode.system),
    );
  }

  Future<void> _store(String key, String? value) async {
    value == null ? await _prefs.remove(key) : await _prefs.setString(key, value);
    ref.invalidateSelf();
  }

  /// Blank restores the build-time default.
  Future<void> setApiUrl(String url) {
    final value = normaliseBaseUrl(url);
    return _store('api_url', value.isEmpty ? null : value);
  }

  Future<void> setLanguage(String? code) => _store('language', code);
  Future<void> setAreaUnit(AreaUnit unit) => _store('area_unit', unit.name);
  Future<void> setYieldUnit(YieldUnit unit) => _store('yield_unit', unit.name);
  Future<void> setThemeMode(ThemeMode mode) => _store('theme', mode.name);
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// The language the app is showing: the user's choice, else the phone's ('ur' or 'en').
final languageProvider = Provider<String>((ref) {
  final chosen = ref.watch(settingsProvider.select((s) => s.languageCode));
  final code = chosen ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return code == 'ur' ? 'ur' : 'en';
});

// ---------- session ----------

class Session {
  const Session({this.token, this.name = ''});
  final String? token;
  final String name;
  bool get loggedIn => token != null;
}

class AuthController extends Notifier<Session> {
  @override
  Session build() => Session(
    token: ref.watch(initialTokenProvider),
    name: ref.watch(sharedPrefsProvider).getString('display_name') ?? '',
  );

  Future<void> _start(AuthSession session) async {
    final name = session.user.displayName.isEmpty ? session.user.username : session.user.displayName;
    await ref.read(tokenStoreProvider).write(session.accessToken);
    await ref.read(sharedPrefsProvider).setString('display_name', name);
    state = Session(token: session.accessToken, name: name);
  }

  Future<void> login(String username, String password) async =>
      _start(await ref.read(repositoryProvider).login(username, password));

  Future<void> register(String username, String password, String displayName) async =>
      _start(await ref.read(repositoryProvider).register(username, password, displayName));

  Future<void> logout() async {
    if (!state.loggedIn) return;
    state = const Session();
    await ref.read(tokenStoreProvider).write(null);
    await ref.read(responseCacheProvider).clear();
    await ref.read(sharedPrefsProvider).remove('display_name');
  }
}

final authProvider = NotifierProvider<AuthController, Session>(AuthController.new);

// ---------- demo-data flags ----------

class DemoFlags extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() {
    ref.watch(settingsProvider.select((s) => s.apiBaseUrl)); // reset for a new server
    return const {};
  }

  void merge(Map<String, bool> flags) {
    final next = {...state, ...flags};
    if (next.length != state.length || next.entries.any((e) => state[e.key] != e.value)) state = next;
  }
}

final demoFlagsProvider = NotifierProvider<DemoFlags, Map<String, bool>>(DemoFlags.new);

// ---------- API ----------

final responseCacheProvider = Provider((ref) => ResponseCache(ref.watch(sharedPrefsProvider)));

final repositoryProvider = Provider<AgriRepository>((ref) {
  final url = ref.watch(settingsProvider.select((s) => s.apiBaseUrl));
  final dio = buildDio(
    url,
    ApiInterceptor(
      // A response can arrive after the server address changed; ignore it then.
      token: () => ref.mounted ? ref.read(authProvider).token : null,
      onUnauthorized: () {
        if (ref.mounted) ref.read(authProvider.notifier).logout();
      },
    ),
    language: ref.watch(languageProvider),
  );
  ref.onDispose(dio.close);
  return AgriRepository(
    dio,
    ref.watch(responseCacheProvider),
    onSynthetic: (flags) {
      if (ref.mounted) ref.read(demoFlagsProvider.notifier).merge(flags);
    },
  );
});

/// Fetched once per server so the demo badge shows before any prediction.
final healthProvider = FutureProvider<Health>((ref) => ref.watch(repositoryProvider).health());

// ---------- screen data ----------

typedef Point = ({double lat, double lon});

final farmsProvider = FutureProvider<Cached<List<Farm>>>((ref) {
  ref.watch(authProvider.select((s) => s.token));
  return ref.watch(repositoryProvider).farms();
});

class SelectedFarmId extends Notifier<int?> {
  @override
  int? build() => ref.watch(sharedPrefsProvider).getInt('selected_farm');

  Future<void> select(int id) async {
    state = id;
    await ref.read(sharedPrefsProvider).setInt('selected_farm', id);
  }
}

final selectedFarmIdProvider = NotifierProvider<SelectedFarmId, int?>(SelectedFarmId.new);

/// The chosen farm, else the first one; null when the user has none.
final selectedFarmProvider = Provider<AsyncValue<Farm?>>((ref) {
  final id = ref.watch(selectedFarmIdProvider);
  return ref.watch(farmsProvider).whenData((c) => c.data.where((f) => f.id == id).firstOrNull ?? c.data.firstOrNull);
});

final soilProvider = FutureProvider.autoDispose.family<Cached<SoilReport>, Point>(
  (ref, p) => ref.watch(repositoryProvider).soil(p.lat, p.lon),
);

final soilGridProvider = FutureProvider.autoDispose.family<Cached<SoilGrid>, String?>(
  (ref, crop) => ref.watch(repositoryProvider).soilGrid(crop: crop),
);

final suitabilityProvider = FutureProvider.autoDispose.family<Cached<Suitability>, Point>(
  (ref, p) => ref.watch(repositoryProvider).suitability(p.lat, p.lon),
);

typedef CropAt = ({String crop, double lat, double lon});

final forecastProvider = FutureProvider.autoDispose.family<Cached<YieldForecast>, CropAt>(
  (ref, k) => ref.watch(repositoryProvider).forecast(k.crop, k.lat, k.lon),
);

final pricesProvider = FutureProvider.autoDispose.family<Cached<MarketPrices>, String>(
  (ref, crop) => ref.watch(repositoryProvider).prices(crop),
);

// ---------- digital mandi ----------

final listingsProvider = FutureProvider.autoDispose.family<List<AuctionListing>, String>((ref, scope) {
  ref.watch(authProvider.select((s) => s.token));
  return ref.watch(repositoryProvider).listings(scope);
});

final listingProvider = FutureProvider.autoDispose.family<AuctionListing, int>((ref, id) {
  ref.watch(authProvider.select((s) => s.token));
  return ref.watch(repositoryProvider).listing(id);
});

final dealsProvider = FutureProvider.autoDispose<List<EscrowDeal>>((ref) {
  ref.watch(authProvider.select((s) => s.token));
  return ref.watch(repositoryProvider).deals();
});

/// Rabi is sown October to March, kharif April to September.
String seasonFor(DateTime date) => date.month >= 10 || date.month <= 3 ? 'rabi' : 'kharif';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
