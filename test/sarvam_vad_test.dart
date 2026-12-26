import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/voice/sarvam_vad_gate.dart';

Uint8List _toneChunk(int amplitude, {int bytes = 3200}) {
  final out = Uint8List(bytes);
  final view = ByteData.sublistView(out);
  for (var i = 0; i < bytes ~/ 2; i++) {
    view.setInt16(i * 2, i.isEven ? amplitude : -amplitude, Endian.little);
  }
  return out;
}

void main() {
  test('drops initial silence, preserves pre-roll, keeps hangover tail', () {
    final gate = SarvamVadGate(
      preRollChunks: 4,
      hangoverChunks: 3,
      idleCloseChunks: 10,
      maxIdleStopChunks: 20,
    );
    final silence = _toneChunk(20);
    final speech = _toneChunk(2000);

    // First 6 silent chunks send zero bytes to Sarvam.
    for (var i = 0; i < 6; i++) {
      final d = gate.processChunk(silence);
      expect(d.action, VadAction.dropSilence);
      expect(d.chunksToSend, isEmpty);
    }

    // Speech wakes sending with 4 pre-roll chunks + current speech chunk = 5 chunks.
    final start = gate.processChunk(speech);
    expect(start.action, VadAction.sendAudio);
    expect(start.chunksToSend.length, 5);
    expect(start.needsReconnect, isFalse);

    // Hangover tail sends exactly 3 more chunks after speech drops.
    for (var i = 0; i < 3; i++) {
      final tail = gate.processChunk(silence);
      expect(tail.action, VadAction.sendAudio);
    }
    // Next silent chunk stops streaming immediately.
    expect(gate.processChunk(silence).action, VadAction.dropSilence);
  });

  test(
    'closes socket on long idle and reconnects seamlessly on next speech',
    () {
      final gate = SarvamVadGate(
        preRollChunks: 2,
        hangoverChunks: 0,
        idleCloseChunks: 5,
        maxIdleStopChunks: 12,
      );
      final silence = _toneChunk(15);
      final speech = _toneChunk(2500);

      VadAction? last;
      for (var i = 0; i < 5; i++) {
        last = gate.processChunk(silence).action;
      }
      expect(last, VadAction.closeIdleSocket);
      expect(gate.isSocketSleeping, isTrue);

      // Next word triggers auto-reconnect with pre-roll preserved.
      final wake = gate.processChunk(speech);
      expect(wake.action, VadAction.sendAudio);
      expect(wake.needsReconnect, isTrue);
      expect(wake.chunksToSend.length, 3); // 2 pre-roll + 1 speech
      expect(gate.isSocketSleeping, isFalse);

      // Prolonged total silence shuts off mic completely.
      VadAction? idleStop;
      for (var i = 0; i < 12; i++) {
        idleStop = gate.processChunk(silence).action;
      }
      expect(idleStop, VadAction.stopMicIdle);
    },
  );
}
