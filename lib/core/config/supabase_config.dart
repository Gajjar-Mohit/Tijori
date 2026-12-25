import 'local_keys.dart';

/// Runtime configuration loaded from `--dart-define` / `--dart-define-from-file`
/// first, falling back to gitignored `lib/core/config/local_keys.dart`.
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

  static String get url {
    final env = _clean(_rawUrl);
    return env.isNotEmpty ? env : _clean(LocalKeys.supabaseUrl);
  }

  /// Active public client key (`SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_ANON_KEY`,
  /// or local `LocalKeys.supabasePublishableKey`).
  static String get publishableKey {
    final primary = _clean(_rawPublishableKey);
    if (primary.isNotEmpty) return primary;
    final fallback = _clean(_rawAnonKeyFallback);
    if (fallback.isNotEmpty) return fallback;
    return _clean(LocalKeys.supabasePublishableKey);
  }

  /// True when both URL and public key are present.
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
      return 'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY (set in local_keys.dart or --dart-define-from-file=.env).';
    }
    if (url.isEmpty) return 'Missing SUPABASE_URL.';
    if (publishableKey.isEmpty) {
      return 'Missing SUPABASE_PUBLISHABLE_KEY (or SUPABASE_ANON_KEY).';
    }
    if (!looksSafePublicKey) {
      return 'Refused unsafe key type on client. Use a publishable/anon key.';
    }
    return null;
  }
}
