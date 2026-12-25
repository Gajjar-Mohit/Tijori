import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/config/supabase_config.dart';

void main() {
  test(
    'SupabaseConfig defaults safely to offline-only when dart-defines omitted',
    () {
      expect(SupabaseConfig.isConfigured, isFalse);
      expect(SupabaseConfig.looksSafePublicKey, isTrue);
    },
  );
}
