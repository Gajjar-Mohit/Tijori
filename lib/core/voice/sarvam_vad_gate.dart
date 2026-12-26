import 'dart:math' as math;
import 'dart:typed_data';

/// Action decided by [SarvamVadGate] for each 100 ms PCM16 audio chunk.
enum VadAction {
  /// Drop silence locally (0 bytes sent to Sarvam).
  dropSilence,

  /// Send [SarvamVadDecision.chunksToSend] over the active WebSocket.
  sendAudio,

  /// Silence exceeded [SarvamVadGate.idleCloseChunks]: close the WebSocket
  /// to stop idle billing while keeping the local mic gate warm.
  closeIdleSocket,

  /// Silence exceeded [SarvamVadGate.maxIdleStopChunks]: stop mic completely.
  stopMicIdle,
}

class SarvamVadDecision {
  const SarvamVadDecision({
    required this.action,
    this.chunksToSend = const [],
    this.needsReconnect = false,
  });

  final VadAction action;
  final List<Uint8List> chunksToSend;
  final bool needsReconnect;
}

/// Computes the RMS amplitude (0..32768) of little-endian signed PCM16 audio.
double computePcm16Rms(Uint8List bytes) {
  final sampleCount = bytes.length ~/ 2;
  if (sampleCount == 0) return 0;
  final data = ByteData.sublistView(bytes);
  var sumSquares = 0.0;
  for (var i = 0; i < sampleCount; i++) {
    final s = data.getInt16(i * 2, Endian.little).toDouble();
    sumSquares += s * s;
  }
  return math.sqrt(sumSquares / sampleCount);
}

/// Client-side Voice Activity Detection gate for Sarvam realtime streaming.
///
/// Goals:
/// - **Zero clipped words:** keeps a 400 ms pre-roll ring buffer while silent
///   and flushes it first the moment speech begins.
/// - **Clean final transcripts:** keeps sending for 1.0 s after speech drops
///   so Sarvam receives its `silence_duration_ms: 700` pause trigger.
/// - **Zero wasted credits on pauses:** sends 0 bytes while the user thinks
///   silently, closes the WebSocket after 12 s of silence (auto-reopening on
///   the next spoken word), and shuts off a forgotten mic after 90 s.
class SarvamVadGate {
  SarvamVadGate({
    this.baseSpeechThreshold = 420.0,
    this.preRollChunks = 4,
    this.hangoverChunks = 10,
    this.idleCloseChunks = 120,
    this.maxIdleStopChunks = 900,
  });

  /// Minimum RMS level considered speech (~-38 dBFS for PCM16).
  final double baseSpeechThreshold;

  /// 100 ms chunks retained locally during silence (4 = 400 ms pre-roll).
  final int preRollChunks;

  /// 100 ms chunks kept streaming after speech stops (10 = 1.0 s tail).
  final int hangoverChunks;

  /// Consecutive silent chunks before closing the idle WebSocket (120 = 12 s).
  final int idleCloseChunks;

  /// Consecutive silent chunks before stopping the mic entirely (900 = 90 s).
  final int maxIdleStopChunks;

  final List<Uint8List> _preRoll = [];
  int _hangoverLeft = 0;
  int _silentChunks = 0;
  bool _socketSleeping = false;
  bool _closedFired = false;
  double _noiseFloor = 120.0;

  bool get isSocketSleeping => _socketSleeping;

  /// Current dynamic threshold adapted gently to steady shop background noise.
  double get currentThreshold =>
      math.max(baseSpeechThreshold, (_noiseFloor * 2.6).clamp(0.0, 1400.0));

  /// Called when the socket is opened or reopened by the transport layer.
  void markSocketActive() {
    _socketSleeping = false;
    _closedFired = false;
  }

  /// Processes one 100 ms PCM16 chunk and returns what the transport should do.
  SarvamVadDecision processChunk(Uint8List chunk) {
    final rms = computePcm16Rms(chunk);
    final isSpeech = rms >= currentThreshold;

    if (isSpeech) {
      final wasSleeping = _socketSleeping;
      _socketSleeping = false;
      _closedFired = false;
      _silentChunks = 0;
      _hangoverLeft = hangoverChunks;

      // Flush buffered pre-roll chunks first so the opening syllable isn't lost.
      final out = <Uint8List>[..._preRoll, chunk];
      _preRoll.clear();
      return SarvamVadDecision(
        action: VadAction.sendAudio,
        chunksToSend: out,
        needsReconnect: wasSleeping,
      );
    }

    // Track slow ambient noise floor only during silence (never during speech).
    _noiseFloor = (_noiseFloor * 0.94) + (rms * 0.06);

    // Stay streaming briefly after speech ends so Sarvam emits transcript.final.
    if (_hangoverLeft > 0) {
      _hangoverLeft -= 1;
      return SarvamVadDecision(
        action: VadAction.sendAudio,
        chunksToSend: [chunk],
      );
    }

    // Silent & past hangover: keep only the latest 400 ms pre-roll locally.
    _preRoll.add(chunk);
    if (_preRoll.length > preRollChunks) {
      _preRoll.removeAt(0);
    }

    _silentChunks += 1;
    if (_silentChunks >= maxIdleStopChunks) {
      return const SarvamVadDecision(action: VadAction.stopMicIdle);
    }
    if (_silentChunks >= idleCloseChunks && !_closedFired) {
      _closedFired = true;
      _socketSleeping = true;
      return const SarvamVadDecision(action: VadAction.closeIdleSocket);
    }

    return const SarvamVadDecision(action: VadAction.dropSilence);
  }

  /// Resets internal state for a fresh session.
  void reset() {
    _preRoll.clear();
    _hangoverLeft = 0;
    _silentChunks = 0;
    _socketSleeping = false;
    _closedFired = false;
    _noiseFloor = 120.0;
  }
}
