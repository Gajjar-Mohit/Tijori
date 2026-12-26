import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:record/record.dart';

import '../../core/errors/app_error.dart';
import '../../core/logging/logger.dart';
import '../../core/voice/sarvam_realtime_protocol.dart';
import '../../core/voice/sarvam_vad_gate.dart';
import '../../core/voice/speech_to_text.dart';

/// Live speech-to-text over Sarvam's realtime WebSocket (`saaras:v4`).
///
/// Uses client-side [SarvamVadGate] silence gating so:
/// - **Thinking pauses send 0 bytes** to Sarvam (zero wasted credits).
/// - **400 ms pre-roll ring buffer** prevents clipping the first word.
/// - **1.0 s hangover tail** lets Sarvam finalize utterances cleanly.
/// - **12 s idle auto-sleep** closes the WebSocket while keeping local RMS
///   detection warm so speaking again reconnects automatically.
/// - **90 s total idle** shuts off a forgotten mic cleanly.
class SarvamSpeechToText implements SpeechToText {
  SarvamSpeechToText({
    required this._apiKey,
    AudioRecorder? recorder,
    this._baseUrl = 'wss://api.sarvam.ai/speech-to-text-realtime/ws',
    SarvamVadGate? vadGate,
  }) : _recorder = recorder ?? AudioRecorder(),
       _vad = vadGate ?? SarvamVadGate();

  final String _apiKey;
  final String _baseUrl;
  final AudioRecorder _recorder;
  final SarvamVadGate _vad;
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
    _vad.reset();
    final session = _Session(
      languageCode: languageCode == 'unknown' ? 'auto' : languageCode,
    );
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

      // Start the mic locally first; socket connects lazily on speech so
      // silent thinking time before the first word costs zero Sarvam credits.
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
    } on SocketException {
      await _fail(session, _offline);
    } on TimeoutException {
      await _fail(session, _offline);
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

  Future<void> _ensureSocket(_Session session) async {
    if (_session != session || session.stopping) return;
    final current = session.socket;
    if (current != null && current.readyState == WebSocket.open) return;
    if (session.connecting) return;

    session.connecting = true;
    session.ended = Completer<void>();
    try {
      final socket = await WebSocket.connect(
        sarvamRealtimeUri(
          base: _baseUrl,
          languageCode: session.languageCode,
        ).toString(),
        headers: {'Api-Subscription-Key': _apiKey},
      ).timeout(const Duration(seconds: 8));
      if (_session != session || session.stopping) {
        unawaited(socket.close());
        return;
      }
      session.socket = socket;
      _vad.markSocketActive();
      socket.listen(
        (raw) => _onMessage(session, raw),
        onError: (Object _) => _onClosed(session, socket),
        onDone: () => _onClosed(session, socket),
      );
      _flushSendQueue(session);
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
    } finally {
      session.connecting = false;
    }
  }

  void _onAudio(_Session session, Uint8List data) {
    if (_session != session || session.stopping) return;
    session.pcmAccumulator.addAll(data);

    while (session.pcmAccumulator.length >= kSarvamChunkBytes) {
      final chunk = Uint8List.fromList(
        session.pcmAccumulator.sublist(0, kSarvamChunkBytes),
      );
      session.pcmAccumulator.removeRange(0, kSarvamChunkBytes);

      final decision = _vad.processChunk(chunk);
      switch (decision.action) {
        case VadAction.dropSilence:
          break;
        case VadAction.sendAudio:
          session.sendQueue.addAll(decision.chunksToSend);
          // Cap pending queue while connecting (max ~4 s) to avoid unbounded RAM.
          while (session.sendQueue.length > 40) {
            session.sendQueue.removeAt(0);
          }
          if (decision.needsReconnect || session.socket == null) {
            unawaited(_ensureSocket(session));
          } else {
            _flushSendQueue(session);
          }
        case VadAction.closeIdleSocket:
          _sleepSocket(session);
        case VadAction.stopMicIdle:
          unawaited(stop());
          return;
      }
    }
  }

  void _flushSendQueue(_Session session) {
    final socket = session.socket;
    if (socket == null || socket.readyState != WebSocket.open) return;
    while (session.sendQueue.isNotEmpty) {
      socket.add(sarvamAudioMessage(session.sendQueue.removeAt(0)));
    }
  }

  /// Gracefully closes an idle WebSocket without stopping local mic monitoring.
  void _sleepSocket(_Session session) {
    final socket = session.socket;
    if (socket == null) return;
    session.socket = null;
    session.sleepingSockets.add(socket);
    if (socket.readyState == WebSocket.open) {
      try {
        socket.add(kSarvamEndMessage);
      } catch (_) {}
      // Allow server a brief moment to emit any final transcript before closing.
      unawaited(
        Future<void>.delayed(const Duration(seconds: 2)).then((_) {
          session.sleepingSockets.remove(socket);
          return socket.close();
        }),
      );
    } else {
      session.sleepingSockets.remove(socket);
      unawaited(socket.close());
    }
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

  void _onClosed(_Session session, WebSocket socket) {
    if (session.sleepingSockets.remove(socket)) return;
    session.complete();
    if (_session == session && session.socket == socket && !session.stopping) {
      session.socket = null;
      // Treat clean server-side idle closes softly so user keeps speaking cleanly.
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
        _flushSendQueue(session);
        if (session.pcmAccumulator.isNotEmpty) {
          socket.add(sarvamAudioMessage(session.pcmAccumulator));
          session.pcmAccumulator.clear();
        }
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
      for (final s in session.sleepingSockets) {
        unawaited(s.close());
      }
      session.sleepingSockets.clear();
    }
  }

  Future<void> _release(_Session session) async {
    try {
      await session.audio?.cancel();
      await _recorder.stop();
    } catch (_) {}
    unawaited(session.socket?.close());
    for (final s in session.sleepingSockets) {
      unawaited(s.close());
    }
    session.sleepingSockets.clear();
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
  _Session({required this.languageCode});

  final String languageCode;
  final List<int> pcmAccumulator = [];
  final List<Uint8List> sendQueue = [];
  final Set<WebSocket> sleepingSockets = {};
  Completer<void> ended = Completer<void>();
  StreamSubscription<Uint8List>? audio;
  WebSocket? socket;
  bool connecting = false;
  bool stopping = false;

  void complete() {
    if (!ended.isCompleted) ended.complete();
  }
}
