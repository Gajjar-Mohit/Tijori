import '../errors/app_error.dart';

/// Transcript event emitted by [SpeechToText.transcripts].
sealed class TranscriptEvent {
  const TranscriptEvent();
}

final class PartialTranscriptEvent extends TranscriptEvent {
  const PartialTranscriptEvent(this.text);
  final String text;
}

final class FinalTranscriptEvent extends TranscriptEvent {
  const FinalTranscriptEvent(this.text);
  final String text;
}

final class SpeechErrorEvent extends TranscriptEvent {
  const SpeechErrorEvent(this.error);
  final VoiceError error;
}

/// Abstract streaming speech-to-text interface.
///
/// Part 2 plugs in Sarvam streaming ASR behind this interface.
abstract interface class SpeechToText {
  Stream<TranscriptEvent> get transcripts;
  bool get isListening;
  bool get isDemo;

  Future<void> start({String languageCode = 'hi-IN'});
  Future<void> stop();
  void dispose();
}
