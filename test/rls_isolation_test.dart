import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/config/supabase_config.dart';

void main() {
  test(
    'SupabaseConfig cleans quotes and rejects service_role / secret keys',
    () {
      expect(
        SupabaseConfig.cleanValue(' "https://example.supabase.co" '),
        'https://example.supabase.co',
      );
      expect(
        SupabaseConfig.cleanValue("'sb_publishable_abc123'"),
        'sb_publishable_abc123',
      );
      expect(SupabaseConfig.isSafePublicKey('sb_publishable_abc123'), isTrue);
      expect(
        SupabaseConfig.isSafePublicKey('eyJhbGciOiJIUzI1NiJ9.anon'),
        isTrue,
      );
      expect(SupabaseConfig.isSafePublicKey('sb_secret_xyz'), isFalse);
      expect(SupabaseConfig.isSafePublicKey('my-service_role-key'), isFalse);
    },
  );
}
