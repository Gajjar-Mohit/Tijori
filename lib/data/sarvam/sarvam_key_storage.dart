import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/config/local_keys.dart';

/// Stores the user-entered Sarvam AI API subscription key strictly inside
/// platform secure storage (Android Keystore / iOS Keychain).
///
/// Never bundled in the APK, committed to git, logged, or synced to Supabase.
class SarvamKeyStorage {
  SarvamKeyStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _keyName = 'tijori_sarvam_api_key_v1';

  final FlutterSecureStorage _storage;

  Future<String?> readKey() async {
    final value = await _storage.read(key: _keyName);
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<void> saveKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await clearKey();
      return;
    }
    await _storage.write(key: _keyName, value: trimmed);
  }

  Future<void> clearKey() => _storage.delete(key: _keyName);
}

final sarvamKeyStorageProvider = Provider<SarvamKeyStorage>((ref) {
  return SarvamKeyStorage();
});

class SarvamApiKeyNotifier extends Notifier<String?> {
  @override
  String? build() {
    Future.microtask(_load);
    final local = LocalKeys.sarvamApiKey.trim();
    return local.isEmpty ? null : local;
  }

  Future<void> _load() async {
    final stored = await ref.read(sarvamKeyStorageProvider).readKey();
    if (stored != null && stored.isNotEmpty) {
      state = stored;
      return;
    }
    final local = LocalKeys.sarvamApiKey.trim();
    state = local.isEmpty ? null : local;
  }

  Future<void> save(String apiKey) async {
    final trimmed = apiKey.trim();
    await ref.read(sarvamKeyStorageProvider).saveKey(trimmed);
    state = trimmed.isEmpty ? null : trimmed;
  }

  Future<void> clear() async {
    await ref.read(sarvamKeyStorageProvider).clearKey();
    state = null;
  }
}

final sarvamApiKeyProvider = NotifierProvider<SarvamApiKeyNotifier, String?>(
  SarvamApiKeyNotifier.new,
);
