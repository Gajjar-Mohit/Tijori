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
/// so each script is synthesised once and replayed from the device cache.
class SarvamSummarySpeaker {
  SarvamSummarySpeaker({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client();

  static const _model = 'bulbul:v4-flash';

  /// Verified Bulbul v4 Flash speaker personas (docs.sarvam.ai).
  /// `shubh_enhi_ads` is the official v4-flash default and works across all
  /// supported BCP-47 language codes including `gu-IN` and `en-IN`.
  static String speakerFor(String languageCode) => switch (languageCode) {
    'hi-IN' => 'kavya_hi_conversational',
    _ => 'shubh_enhi_ads',
  };

  final String apiKey;
  final http.Client _client;
  AudioPlayer? _player;
  int _generation = 0;

  /// Returns once playback has started; later chunks follow automatically.
  Future<void> play(String text, {required String languageCode}) async {
    await stop();
    final generation = _generation;
    final files = <File>[];
    for (final chunk in chunkForSpeech(text)) {
      files.add(await _audioFor(chunk, languageCode));
      if (generation != _generation) return;
    }
    if (files.isEmpty) return;
    final player = _player ??= AudioPlayer();
    final started = Completer<void>();
    unawaited(() async {
      try {
        for (final file in files) {
          if (generation != _generation) break;
          final done = player.onPlayerComplete.first;
          await player.play(DeviceFileSource(file.path));
          if (!started.isCompleted) started.complete();
          await done;
        }
        if (!started.isCompleted) started.complete();
      } catch (e, stack) {
        if (!started.isCompleted) started.completeError(e, stack);
      }
    }());
    await started.future;
  }

  Future<File> _audioFor(String text, String languageCode) async {
    final dir = await getTemporaryDirectory();
    final speaker = speakerFor(languageCode);
    final key = sha256
        .convert(utf8.encode('$_model|$speaker|$languageCode|$text'))
        .toString();
    final file = File('${dir.path}/summary_$key.mp3');
    if (await file.exists() && await file.length() > 0) return file;

    final response = await _client
        .post(
          Uri.parse('https://api.sarvam.ai/text-to-speech'),
          headers: {
            'api-subscription-key': apiKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'text': text,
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
    await file.writeAsBytes(base64Decode(audios.first as String), flush: true);
    return file;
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
