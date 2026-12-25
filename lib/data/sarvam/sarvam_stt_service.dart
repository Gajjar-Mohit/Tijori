import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/errors/app_error.dart';
import '../../core/logging/logger.dart';
import '../../core/voice/speech_to_text.dart';

/// Real Sarvam AI Speech-to-Text implementation using `saaras:v4`.
///
/// Verified against `docs.sarvam.ai`:
/// - Endpoint: `POST https://api.sarvam.ai/speech-to-text` (`multipart/form-data`)
/// - Auth header: `api-subscription-key` (stored only in secure storage, never logged)
/// - Audio: 16 kHz mono WAV (`pcm16bits`), max 25 s (under 30 s REST limit)
/// - Mode: `translit` so Hindi/Gujarati/English orders return Romanized text
///   that our deterministic local parser handles with zero extra LLM credits.
class SarvamSpeechToText implements SpeechToText {
  SarvamSpeechToText({
    required this._apiKey,
    AudioRecorder? recorder,
    http.Client? client,
  }) : _recorder = recorder ?? AudioRecorder(),
       _client = client ?? http.Client();

  static final Uri _endpoint = Uri.parse(
    'https://api.sarvam.ai/speech-to-text',
  );
  static const Duration _maxDuration = Duration(seconds: 25);
  static const int _minBytes = 2048;

  final String _apiKey;
  final AudioRecorder _recorder;
  final http.Client _client;
  final StreamController<TranscriptEvent> _controller =
      StreamController<TranscriptEvent>.broadcast();

  bool _isListening = false;
  bool _stopping = false;
  String? _currentPath;
  Timer? _autoStopTimer;

  @override
  Stream<TranscriptEvent> get transcripts => _controller.stream;

  @override
  bool get isListening => _isListening;

  @override
  bool get isDemo => false;

  @override
  Future<void> start({String languageCode = 'unknown'}) async {
    if (_isListening || _stopping) return;
    try {
      final permitted = await _recorder.hasPermission();
      if (!permitted) {
        _controller.add(
          const SpeechErrorEvent(
            VoiceError(
              VoiceErrorCode.permissionDenied,
              'Allow microphone access to create bills by voice.',
            ),
          ),
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final path = p.join(
        dir.path,
        'tijori_voice_${DateTime.now().millisecondsSinceEpoch}.wav',
      );
      _currentPath = path;

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      _isListening = true;
      _controller.add(
        const PartialTranscriptEvent('Listening... tap stop when done'),
      );

      // Cap recording at 25 s to stay under Sarvam's 30 s limit and save credits.
      _autoStopTimer?.cancel();
      _autoStopTimer = Timer(_maxDuration, () {
        unawaited(stop());
      });
    } catch (e) {
      _isListening = false;
      AppLogger.warn('SarvamSTT', 'Mic start failed: $e');
      _controller.add(
        const SpeechErrorEvent(
          VoiceError(
            VoiceErrorCode.permissionDenied,
            'Could not start microphone. Try manual entry.',
          ),
        ),
      );
    }
  }

  @override
  Future<void> stop() async {
    if (!_isListening || _stopping) return;
    _stopping = true;
    _autoStopTimer?.cancel();
    String? path = _currentPath;
    _currentPath = null;

    try {
      final recorded = await _recorder.stop();
      _isListening = false;
      if (recorded != null && recorded.isNotEmpty) {
        path = recorded;
      }
      if (path == null) {
        _controller.add(
          const SpeechErrorEvent(
            VoiceError(
              VoiceErrorCode.tooNoisy,
              'No audio captured. Please retry.',
            ),
          ),
        );
        return;
      }

      final file = File(path);
      if (!await file.exists()) {
        _controller.add(
          const SpeechErrorEvent(
            VoiceError(
              VoiceErrorCode.tooNoisy,
              'No audio captured. Please retry.',
            ),
          ),
        );
        return;
      }

      final len = await file.length();
      if (len < _minBytes) {
        // Avoid wasting Sarvam credits on accidental short taps.
        _controller.add(
          const SpeechErrorEvent(
            VoiceError(
              VoiceErrorCode.tooNoisy,
              'Recording was too short. Hold/speak a bit longer.',
            ),
          ),
        );
        return;
      }

      _controller.add(
        const PartialTranscriptEvent('Transcribing with Sarvam...'),
      );
      final transcript = await _sendAudio(file);
      if (transcript.trim().isEmpty) {
        _controller.add(
          const SpeechErrorEvent(
            VoiceError(
              VoiceErrorCode.tooNoisy,
              'Could not hear clearly. Please repeat.',
            ),
          ),
        );
        return;
      }
      _controller.add(FinalTranscriptEvent(transcript.trim()));
    } on SocketException {
      _controller.add(
        const SpeechErrorEvent(
          VoiceError(
            VoiceErrorCode.offline,
            'No internet connection. Use manual entry.',
          ),
        ),
      );
    } on TimeoutException {
      _controller.add(
        const SpeechErrorEvent(
          VoiceError(
            VoiceErrorCode.offline,
            'Sarvam took too long to respond. Please retry.',
          ),
        ),
      );
    } on VoiceError catch (e) {
      _controller.add(SpeechErrorEvent(e));
    } catch (e) {
      AppLogger.warn('SarvamSTT', 'Transcription failed: $e');
      _controller.add(
        const SpeechErrorEvent(
          VoiceError(
            VoiceErrorCode.unknown,
            'Voice transcription failed. Try manual entry.',
          ),
        ),
      );
    } finally {
      _isListening = false;
      _stopping = false;
      // Delete temp audio immediately so customer voice recordings never linger.
      if (path != null) {
        try {
          final f = File(path);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }
  }

  Future<String> _sendAudio(File audioFile) async {
    final request = http.MultipartRequest('POST', _endpoint)
      ..headers['api-subscription-key'] = _apiKey
      ..fields['model'] = 'saaras:v4'
      ..fields['mode'] = 'translit'
      ..fields['language_code'] = 'unknown'
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          audioFile.path,
          filename: 'order.wav',
        ),
      );

    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 20));
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return (json['transcript'] as String?) ?? '';
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const VoiceError(
        VoiceErrorCode.unknown,
        'Sarvam API key was rejected. Check Settings -> Sarvam AI.',
      );
    }
    if (response.statusCode == 402) {
      throw const VoiceError(
        VoiceErrorCode.unknown,
        'Sarvam credits exhausted. Add credits or use manual entry.',
      );
    }
    if (response.statusCode == 429) {
      throw const VoiceError(
        VoiceErrorCode.unknown,
        'Too many requests. Wait a moment and try again.',
      );
    }
    throw VoiceError(
      VoiceErrorCode.unknown,
      'Sarvam service error (HTTP ${response.statusCode}). Try manual entry.',
    );
  }

  @override
  void dispose() {
    _autoStopTimer?.cancel();
    unawaited(_recorder.dispose());
    _client.close();
    _controller.close();
  }
}
