/// Runtime configuration loaded strictly from `--dart-define` or
/// `--dart-define-from-file` at build/run time.
///
/// Never bundles `.env` into app assets and never accepts a `service_role` or
/// secret key on the client.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// True when both URL and publishable key were provided at build time.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Defensive check: rejects accidental `service_role` / secret keys.
  static bool get looksSafePublicKey {
    if (!isConfigured) return true;
    final lower = publishableKey.toLowerCase();
    return !lower.contains('service_role') && !lower.startsWith('sb_secret_');
  }
}
