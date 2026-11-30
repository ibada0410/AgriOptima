import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  const tokens = SecureTokenStore();
  final token = await tokens.read();
  runApp(
    ProviderScope(
      // errors are shown to the user with a "Try again" button instead of silent retries
      retry: (_, _) => null,
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        tokenStoreProvider.overrideWithValue(tokens),
        initialTokenProvider.overrideWithValue(token),
      ],
      child: const AgriOptimaApp(),
    ),
  );
}
