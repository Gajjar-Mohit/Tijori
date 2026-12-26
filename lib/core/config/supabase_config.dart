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

  /// Strips whitespace and accidental surrounding single/double quotes.
  static String cleanValue(String value) {
    var v = value.trim();
    if (v.length >= 2 &&
        ((v.startsWith('"') && v.endsWith('"')) ||
            (v.startsWith("'") && v.endsWith("'")))) {
      v = v.substring(1, v.length - 1).trim();
    }
    return v;
  }

  /// Defensive check: rejects accidental `service_role` / secret keys.
  static bool isSafePublicKey(String key) {
    final trimmed = cleanValue(key);
    if (trimmed.isEmpty) return true;
    final lower = trimmed.toLowerCase();
    return !lower.contains('service_role') && !lower.startsWith('sb_secret_');
  }

  static String get url {
    final env = cleanValue(_rawUrl);
    return env.isNotEmpty ? env : cleanValue(LocalKeys.supabaseUrl);
  }

  /// Active public client key (`SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_ANON_KEY`,
  /// or local `LocalKeys.supabasePublishableKey`).
  static String get publishableKey {
    final primary = cleanValue(_rawPublishableKey);
    if (primary.isNotEmpty) return primary;
    final fallback = cleanValue(_rawAnonKeyFallback);
    if (fallback.isNotEmpty) return fallback;
    return cleanValue(LocalKeys.supabasePublishableKey);
  }

  /// True when both URL and public key are present and URL looks like HTTP(S).
  static bool get isConfigured {
    final u = url;
    final k = publishableKey;
    if (u.isEmpty || k.isEmpty) return false;
    final parsed = Uri.tryParse(u);
    return parsed != null &&
        (parsed.scheme == 'https' || parsed.scheme == 'http') &&
        parsed.host.isNotEmpty;
  }

  static bool get looksSafePublicKey => isSafePublicKey(publishableKey);

  /// Non-secret reason cloud auth is unavailable, if any.
  static String? get unavailableReason {
    if (initError != null && initError!.isNotEmpty) return initError;
    if (url.isEmpty && publishableKey.isEmpty) {
      return 'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY (set in local_keys.dart or --dart-define-from-file=.env).';
    }
    if (url.isEmpty) return 'Missing SUPABASE_URL.';
    if (!isConfigured && url.isNotEmpty && publishableKey.isNotEmpty) {
      return 'Invalid SUPABASE_URL format. Expected https://<ref>.supabase.co.';
    }
    if (publishableKey.isEmpty) {
      return 'Missing SUPABASE_PUBLISHABLE_KEY (or SUPABASE_ANON_KEY).';
    }
    if (!looksSafePublicKey) {
      return 'Refused unsafe key type on client. Use a publishable/anon key.';
    }
    return null;
  }
}
