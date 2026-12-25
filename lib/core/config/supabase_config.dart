/// Runtime configuration loaded strictly from `--dart-define` or
/// `--dart-define-from-file` at build/run time.
///
/// Never bundles `.env` into app assets and never accepts a `service_role` or
/// secret key on the client.
abstract final class SupabaseConfig {
  static const String _rawUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _rawPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _rawAnonKeyFallback = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Safe, non-secret diagnostic if Supabase initialization failed at launch.
  static String? initError;

  static String _clean(String value) {
    var v = value.trim();
    if (v.length >= 2 &&
        ((v.startsWith('"') && v.endsWith('"')) ||
            (v.startsWith("'") && v.endsWith("'")))) {
      v = v.substring(1, v.length - 1).trim();
    }
    return v;
  }

  static String get url => _clean(_rawUrl);

  /// Active public client key (`SUPABASE_PUBLISHABLE_KEY`, or fallback
  /// `SUPABASE_ANON_KEY` if that name is used in the local env file).
  static String get publishableKey {
    final primary = _clean(_rawPublishableKey);
    return primary.isNotEmpty ? primary : _clean(_rawAnonKeyFallback);
  }

  /// True when both URL and public key were provided at build time.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Defensive check: rejects accidental `service_role` / secret keys.
  static bool get looksSafePublicKey {
    if (!isConfigured) return true;
    final lower = publishableKey.toLowerCase();
    return !lower.contains('service_role') && !lower.startsWith('sb_secret_');
  }

  /// Non-secret reason cloud auth is unavailable, if any.
  static String? get unavailableReason {
    if (initError != null && initError!.isNotEmpty) return initError;
    if (url.isEmpty && publishableKey.isEmpty) {
      return 'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY in build defines.';
    }
    if (url.isEmpty) return 'Missing SUPABASE_URL in build defines.';
    if (publishableKey.isEmpty) {
      return 'Missing SUPABASE_PUBLISHABLE_KEY (or SUPABASE_ANON_KEY) in build defines.';
    }
    if (!looksSafePublicKey) {
      return 'Refused unsafe key type on client. Use a publishable/anon key.';
    }
    return null;
  }
}
