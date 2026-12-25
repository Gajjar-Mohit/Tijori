/// Runtime configuration loaded strictly from `--dart-define` or
/// `--dart-define-from-file` at build/run time.
///
/// Never bundles `.env` into app assets and never accepts a `service_role` or
/// secret key on the client.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _anonKeyFallback = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Active public client key (`SUPABASE_PUBLISHABLE_KEY`, or fallback
  /// `SUPABASE_ANON_KEY` if that name is used in the local env file).
  static String get publishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _anonKeyFallback;

  /// True when both URL and public key were provided at build time.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Defensive check: rejects accidental `service_role` / secret keys.
  static bool get looksSafePublicKey {
    if (!isConfigured) return true;
    final lower = publishableKey.toLowerCase();
    return !lower.contains('service_role') && !lower.startsWith('sb_secret_');
  }
}
