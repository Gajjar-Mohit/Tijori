import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/app_providers.dart';
import 'core/config/secure_session_storage.dart';
import 'core/config/supabase_config.dart';
import 'core/logging/logger.dart';
import 'data/database/app_database.dart';
import 'data/database/seed_data.dart';
import 'data/repositories/shop_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured && SupabaseConfig.looksSafePublicKey) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
        authOptions: FlutterAuthClientOptions(
          localStorage: SecureSessionStorage(),
        ),
      );
      SupabaseConfig.initError = null;
      AppLogger.info('Boot', 'Supabase initialized with secure storage');
    } catch (e) {
      SupabaseConfig.initError = 'Supabase init failed: ${e.runtimeType}';
      AppLogger.warn('Boot', 'Supabase init skipped: $e');
    }
  } else if (SupabaseConfig.isConfigured &&
      !SupabaseConfig.looksSafePublicKey) {
    SupabaseConfig.initError = 'Unsafe key refused on client.';
    AppLogger.warn(
      'Boot',
      'Refused unsafe Supabase key on client; running offline-only.',
    );
  }

  final db = AppDatabase();
  await SeedData.seedIfEmpty(db);
  final initialSettings = await ShopRepository(db).getSettings();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(initialSettings),
      ],
      child: const TijoriApp(),
    ),
  );
}
