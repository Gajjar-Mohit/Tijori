import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:record/record.dart';

import '../../core/errors/app_error.dart';
import '../../core/logging/logger.dart';
import '../../core/voice/sarvam_realtime_protocol.dart';
import '../../core/voice/speech_to_text.dart';

/// Live speech-to-text over Sarvam's realtime WebSocket (`saaras:v4`).
///
/// Emits a partial for the words being spoken and a final after each pause.
/// The mic stays open until [stop].
class SarvamSpeechToText implements SpeechToText {
  SarvamSpeechToText({
    required this._apiKey,
    AudioRecorder? recorder,
    this._baseUrl = 'wss://api.sarvam.ai/speech-to-text-realtime/ws',
  }) : _recorder = recorder ?? AudioRecorder();

  final String _apiKey;
  final String _baseUrl;
  final AudioRecorder _recorder;
  final StreamController<TranscriptEvent> _controller =
      StreamController<TranscriptEvent>.broadcast();

  _Session? _session;

  @override
  Stream<TranscriptEvent> get transcripts => _controller.stream;

  @override
  bool get isListening => _session != null;

  @override
  bool get isDemo => false;

  @override
  Future<void> start({String languageCode = 'auto'}) async {
    if (_session != null) return;
    final session = _Session();
    _session = session;

    try {
      if (!await _recorder.hasPermission()) {
        await _fail(
          session,
          const VoiceError(
            VoiceErrorCode.permissionDenied,
            'Allow microphone access to create bills by voice.',
          ),
        );
        return;
      }
      if (_session != session) return;

      // Start the mic before connecting so the first words are not lost.
      final audio = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      if (_session != session) {
        await _recorder.stop();
        return;
      }
      session.audio = audio.listen((data) => _onAudio(session, data));

      final socket = await WebSocket.connect(
        sarvamRealtimeUri(
          base: _baseUrl,
          languageCode: languageCode == 'unknown' ? 'auto' : languageCode,
        ).toString(),
        headers: {'Api-Subscription-Key': _apiKey},
      ).timeout(const Duration(seconds: 8));
      if (_session != session) {
        unawaited(socket.close());
        return;
      }
      session.socket = socket;
      socket.listen(
        (raw) => _onMessage(session, raw),
        onError: (Object _) => _onClosed(session),
        onDone: () => _onClosed(session),
      );
      _flush(session);
    } on SocketException {
      await _fail(session, _offline);
    } on TimeoutException {
      await _fail(session, _offline);
    } on WebSocketException catch (e) {
      AppLogger.warn('SarvamSTT', 'Handshake failed: ${e.message}');
      await _fail(
        session,
        const VoiceError(
          VoiceErrorCode.unknown,
          'Could not connect to Sarvam. Check the API key in Settings.',
        ),
      );
    } catch (e) {
      AppLogger.warn('SarvamSTT', 'Start failed: ${e.runtimeType}');
      await _fail(
        session,
        const VoiceError(
          VoiceErrorCode.unknown,
          'Could not start the microphone. Try manual entry.',
        ),
      );
    }
  }

  static const VoiceError _offline = VoiceError(
    VoiceErrorCode.offline,
    'No internet connection. Use manual entry.',
  );

  void _onAudio(_Session session, Uint8List data) {
    session.buffer.addAll(data);
    _flush(session);
  }

  /// Sends whole 100 ms chunks. Before the socket opens, audio stays buffered.
  void _flush(_Session session, {bool all = false}) {
    final socket = session.socket;
    if (socket == null || socket.readyState != WebSocket.open) return;
    var offset = 0;
    while (session.buffer.length - offset >= kSarvamChunkBytes) {
      socket.add(
        sarvamAudioMessage(
          session.buffer.sublist(offset, offset + kSarvamChunkBytes),
        ),
      );
      offset += kSarvamChunkBytes;
    }
    if (all && session.buffer.length > offset) {
      socket.add(sarvamAudioMessage(session.buffer.sublist(offset)));
      offset = session.buffer.length;
    }
    session.buffer.removeRange(0, offset);
  }

  void _onMessage(_Session session, Object? raw) {
    if (_session != session && !session.stopping) return;
    switch (decodeSarvamMessage(raw)) {
      case SarvamPartial(:final text):
        _emit(PartialTranscriptEvent(text));
      case SarvamFinal(:final text):
        if (text.trim().isNotEmpty) _emit(FinalTranscriptEvent(text.trim()));
      case SarvamSessionEnd():
        session.complete();
      case SarvamFailure(:final error):
        unawaited(_fail(session, error));
      case null:
        break;
    }
  }

  void _onClosed(_Session session) {
    session.complete();
    if (_session == session && !session.stopping) {
      unawaited(
        _fail(
          session,
          const VoiceError(
            VoiceErrorCode.offline,
            'Voice connection lost. Your bill is kept.',
          ),
        ),
      );
    }
  }

  Future<void> _fail(_Session session, VoiceError error) async {
    if (_session != session) return;
    _session = null;
    session.complete();
    await _release(session);
    _emit(SpeechErrorEvent(error));
  }

  @override
  Future<void> stop() async {
    final session = _session;
    if (session == null || session.stopping) return;
    session.stopping = true;
    try {
      await _recorder.stop();
      await session.audio?.cancel();
      final socket = session.socket;
      if (socket != null && socket.readyState == WebSocket.open) {
        _flush(session, all: true);
        // The server sends any remaining final before `session.end`.
        socket.add(kSarvamEndMessage);
        await session.ended.future.timeout(
          const Duration(seconds: 3),
          onTimeout: () {},
        );
      }
    } finally {
      if (_session == session) _session = null;
      unawaited(session.socket?.close());
    }
  }

  Future<void> _release(_Session session) async {
    try {
      await session.audio?.cancel();
      await _recorder.stop();
    } catch (_) {}
    unawaited(session.socket?.close());
  }

  void _emit(TranscriptEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  @override
  void dispose() {
    final session = _session;
    _session = null;
    unawaited(() async {
      if (session != null) await _release(session);
      await _recorder.dispose();
      await _controller.close();
    }());
  }
}

class _Session {
  final List<int> buffer = [];
  final Completer<void> ended = Completer<void>();
  StreamSubscription<Uint8List>? audio;
  WebSocket? socket;
  bool stopping = false;

  void complete() {
    if (!ended.isCompleted) ended.complete();
  }
}
