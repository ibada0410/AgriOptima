/// Persistence: secure token storage and the offline cache of last results.
library;

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String? value);
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'auth_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      return null; // unreadable keystore: simply ask the user to log in again
    }
  }

  @override
  Future<void> write(String? value) =>
      value == null ? _storage.delete(key: _key) : _storage.write(key: _key, value: value);
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String? value) async => this.value = value;
}

class CacheEntry {
  const CacheEntry(this.data, this.savedAt);
  final dynamic data;
  final DateTime savedAt;
}

/// Keeps the newest [maxEntries] responses for offline use.
class ResponseCache {
  ResponseCache(this._prefs, {this.maxEntries = 40});

  static const _prefix = 'cache:';
  static const _index = 'cache_index';
  final SharedPreferences _prefs;
  final int maxEntries;

  CacheEntry? read(String key) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return CacheEntry(map['data'], DateTime.parse(map['saved_at'] as String));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Object? data, DateTime now) async {
    try {
      final keys = _prefs.getStringList(_index) ?? <String>[];
      keys
        ..remove(key)
        ..add(key);
      while (keys.length > maxEntries) {
        await _prefs.remove('$_prefix${keys.removeAt(0)}');
      }
      await _prefs.setString('$_prefix$key', jsonEncode({'saved_at': now.toIso8601String(), 'data': data}));
      await _prefs.setStringList(_index, keys);
    } catch (_) {
      // A full browser storage must never break a successful request.
    }
  }

  /// Removes everything cached (used on logout so accounts do not mix).
  Future<void> clear() async {
    for (final key in _prefs.getStringList(_index) ?? <String>[]) {
      await _prefs.remove('$_prefix$key');
    }
    await _prefs.remove(_index);
  }
}
