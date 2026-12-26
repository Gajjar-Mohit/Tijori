import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../core/hisaab/day_report.dart';
import 'sarvam_key_storage.dart';

/// Reads the daily summary with Sarvam Bulbul. Audio is billed per character,
/// so each store's summary is saved in persistent app storage and reused until
/// data in that store changes (or language/day changes).
class SarvamSummarySpeaker {
  SarvamSummarySpeaker({
    required this.apiKey,
    http.Client? client,
    Future<Directory> Function()? cacheDirectoryProvider,
  }) : _client = client ?? http.Client(),
       _cacheDirectoryProvider =
           cacheDirectoryProvider ?? _defaultCacheDirectory;

  static const _model = 'bulbul:v4-flash';

  /// Verified Bulbul v4 Flash speaker personas (docs.sarvam.ai).
  /// `shubh_enhi_ads` is the official v4-flash default and works across all
  /// supported BCP-47 language codes including `gu-IN` and `en-IN`.
  static String speakerFor(String languageCode) => switch (languageCode) {
    'hi-IN' => 'kavya_hi_conversational',
    _ => 'shubh_enhi_ads',
  };

  static Future<Directory> _defaultCacheDirectory() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/summary_audio');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  final String apiKey;
  final http.Client _client;
  final Future<Directory> Function() _cacheDirectoryProvider;
  AudioPlayer? _player;
  int _generation = 0;

  String _storePrefix(String cacheScope) {
    final scopeHash = sha256
        .convert(utf8.encode(cacheScope))
        .toString()
        .substring(0, 12);
    return 'summary_${scopeHash}_';
  }

  /// Hash identifying the current day + shop data snapshot. Multiple languages
  /// share the same [dataHash] so switching languages with no shop updates
  /// keeps every already-generated language cached on disk (zero extra cost).
  String _dataHash(String dataVersion) => sha256
      .convert(utf8.encode('$_model|$dataVersion'))
      .toString()
      .substring(0, 16);

  /// Hash identifying the specific language + speaker + script text.
  String _langHash({
    required String languageCode,
    required String speaker,
    required String text,
  }) => sha256
      .convert(utf8.encode('$speaker|$languageCode|$text'))
      .toString()
      .substring(0, 12);

  /// Returns true when the exact audio for this summary is already cached
  /// on disk (so replaying costs zero Sarvam credits).
  Future<bool> isCached(
    String text, {
    required String languageCode,
    String cacheScope = 'default',
    String dataVersion = '',
  }) async {
    final dir = await _cacheDirectoryProvider();
    final speaker = speakerFor(languageCode);
    final prefix = _storePrefix(cacheScope);
    final dHash = _dataHash(dataVersion);
    final lHash = _langHash(
      languageCode: languageCode,
      speaker: speaker,
      text: text,
    );
    final chunks = chunkForSpeech(text);
    if (chunks.isEmpty) return false;
    for (var i = 0; i < chunks.length; i++) {
      final f = File('${dir.path}/$prefix${dHash}_${lHash}_$i.mp3');
      if (!await f.exists() || await f.length() == 0) return false;
    }
    return true;
  }

  /// Resolves cached MP3 files or synthesizes fresh audio when data changed.
  /// Keeps ALL languages cached for the current day + [dataVersion] so
  /// switching languages with no shop updates costs zero extra tokens, and
  /// deletes only stale files from older days or older data versions.
  Future<({List<File> files, bool fromCache})> prepareAudio(
    String text, {
    required String languageCode,
    String cacheScope = 'default',
    String dataVersion = '',
  }) async {
    final dir = await _cacheDirectoryProvider();
    final speaker = speakerFor(languageCode);
    final prefix = _storePrefix(cacheScope);
    final dHash = _dataHash(dataVersion);
    final lHash = _langHash(
      languageCode: languageCode,
      speaker: speaker,
      text: text,
    );
    final keepPrefix = '$prefix${dHash}_';
    final chunks = chunkForSpeech(text);
    final files = <File>[];
    var fromCache = true;

    for (var i = 0; i < chunks.length; i++) {
      final file = File('${dir.path}/$prefix${dHash}_${lHash}_$i.mp3');
      if (await file.exists() && await file.length() > 0) {
        files.add(file);
        continue;
      }
      fromCache = false;
      final response = await _client
          .post(
            Uri.parse('https://api.sarvam.ai/text-to-speech'),
            headers: {
              'api-subscription-key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'text': chunks[i],
              'language_code': languageCode,
              'speaker': speaker,
              'model': _model,
              'output_audio_codec': 'mp3',
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw HttpException('Sarvam speech failed (${response.statusCode})');
      }
      final audios =
          (jsonDecode(response.body) as Map<String, dynamic>)['audios'] as List;
      await file.writeAsBytes(
        base64Decode(audios.first as String),
        flush: true,
      );
      files.add(file);
    }

    // Remove only stale files from older days or older data versions; keep
    // other languages generated for the exact same day + data snapshot!
    if (!fromCache) {
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (name.startsWith(prefix) && !name.startsWith(keepPrefix)) {
          try {
            await entity.delete();
          } catch (_) {
            // Best-effort cleanup.
          }
        }
      }
    }

    return (files: files, fromCache: fromCache);
  }

  /// Plays the summary audio (reusing cached MP3s whenever data is unchanged).
  /// Calls [onComplete] when playback ends naturally.
  Future<bool> play(
    String text, {
    required String languageCode,
    String cacheScope = 'default',
    String dataVersion = '',
    void Function()? onComplete,
  }) async {
    await stop();
    final generation = _generation;
    final prepared = await prepareAudio(
      text,
      languageCode: languageCode,
      cacheScope: cacheScope,
      dataVersion: dataVersion,
    );
    if (generation != _generation || prepared.files.isEmpty) {
      return prepared.fromCache;
    }

    final player = _player ??= AudioPlayer();
    final started = Completer<void>();
    unawaited(() async {
      try {
        for (final file in prepared.files) {
          if (generation != _generation) break;
          final done = player.onPlayerComplete.first;
          await player.play(DeviceFileSource(file.path));
          if (!started.isCompleted) started.complete();
          await done;
        }
        if (!started.isCompleted) started.complete();
        if (generation == _generation) onComplete?.call();
      } catch (e, stack) {
        if (!started.isCompleted) started.completeError(e, stack);
      }
    }());
    await started.future;
    return prepared.fromCache;
  }

  Future<void> stop() async {
    _generation++;
    await _player?.stop();
  }

  void dispose() {
    _generation++;
    _client.close();
    unawaited(_player?.dispose());
  }
}

/// Null until a Sarvam key is saved; the summary is then shown as text only.
final summarySpeakerProvider = Provider<SarvamSummarySpeaker?>((ref) {
  final key = ref.watch(sarvamApiKeyProvider);
  if (key == null || key.isEmpty) return null;
  final speaker = SarvamSummarySpeaker(apiKey: key);
  ref.onDispose(speaker.dispose);
  return speaker;
});
