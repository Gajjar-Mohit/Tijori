import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_providers.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/logging/logger.dart';

/// Provides the active [SupabaseClient] when configured, or `null` in
/// offline-only dev/test runs without `--dart-define` keys.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseConfig.isConfigured || !SupabaseConfig.looksSafePublicKey) {
    return null;
  }
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});

/// Handles real Supabase Email OTP authentication and session management.
class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  SupabaseClient? get _client => _ref.read(supabaseClientProvider);

  bool get isCloudConfigured => _client != null;

  User? get currentUser => _client?.auth.currentUser;

  /// Sends a one-time verification code to [email].
  Future<void> sendEmailOtp(String email) async {
    final trimmed = email.trim().toLowerCase();
    if (!_looksLikeEmail(trimmed)) {
      throw const ValidationError(
        'Enter a valid email address',
        field: 'email',
      );
    }
    final client = _client;
    if (client == null) {
      throw const ValidationError(
        'Cloud sync is not configured in this build. Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.',
      );
    }
    try {
      await client.auth.signInWithOtp(email: trimmed, shouldCreateUser: true);
      AppLogger.info('Auth', 'Email OTP requested');
    } on AuthException catch (e) {
      AppLogger.warn('Auth', 'sendEmailOtp failed: ${e.message}');
      throw ValidationError(e.message, field: 'email');
    }
  }

  /// Verifies the Email OTP [token] and updates local session ownership.
  Future<User> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedToken = token.trim();
    if (!_looksLikeEmail(trimmedEmail)) {
      throw const ValidationError(
        'Enter a valid email address',
        field: 'email',
      );
    }
    if (trimmedToken.length < 6 || trimmedToken.length > 8) {
      throw const ValidationError(
        'Enter the code from your email',
        field: 'otp',
      );
    }
    final client = _client;
    if (client == null) {
      throw const ValidationError(
        'Cloud sync is not configured in this build.',
      );
    }
    try {
      final response = await client.auth.verifyOTP(
        email: trimmedEmail,
        token: trimmedToken,
        type: OtpType.email,
      );
      final user = response.user ?? client.auth.currentUser;
      if (user == null) {
        throw const ValidationError('Verification succeeded without a user');
      }
      await _ref
          .read(shopRepositoryProvider)
          .signIn(
            userId: user.id,
            email: user.email ?? trimmedEmail,
            ownerName: user.email?.split('@').first,
          );
      AppLogger.info('Auth', 'Email OTP verified');
      return user;
    } on AuthException catch (e) {
      AppLogger.warn('Auth', 'verifyEmailOtp failed: ${e.message}');
      throw ValidationError(e.message, field: 'otp');
    }
  }

  /// Allows local offline demo sign-in only when cloud keys are absent (dev/tests).
  Future<void> continueOfflineDemo({required String email}) async {
    final trimmed = email.trim().isEmpty
        ? 'demo@tijori.local'
        : email.trim().toLowerCase();
    await _ref
        .read(shopRepositoryProvider)
        .signIn(userId: null, email: trimmed, wipeIfDifferentUser: false);
  }

  /// Restores active Supabase session ownership on app launch.
  Future<void> restoreSessionIfAny() async {
    final user = currentUser;
    if (user == null) return;
    await _ref
        .read(shopRepositoryProvider)
        .signIn(
          userId: user.id,
          email: user.email,
          ownerName: user.email?.split('@').first,
          wipeIfDifferentUser: true,
        );
  }

  /// Signs out of Supabase Auth and wipes local user-scoped tables so two
  /// accounts never mix on the same device.
  Future<void> signOut() async {
    final client = _client;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (e) {
        AppLogger.warn('Auth', 'Supabase signOut error: $e');
      }
    }
    await _ref.read(shopRepositoryProvider).signOut(clearLocalData: true);
  }

  static bool _looksLikeEmail(String value) {
    final at = value.indexOf('@');
    if (at <= 0 || at >= value.length - 3) return false;
    final domain = value.substring(at + 1);
    return domain.contains('.') && !value.contains(' ');
  }
}

final authControllerProvider = Provider<AuthController>(AuthController.new);
