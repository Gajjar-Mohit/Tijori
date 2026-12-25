/// Text-to-speech seam for spoken confirmations and daily hisaab readouts.
///
/// Part 2 plugs in Sarvam TTS behind this interface.
abstract interface class TextToSpeech {
  bool get isDemo;
  bool get isSpeaking;

  Future<void> speak(String text, {String languageCode = 'hi-IN'});
  Future<void> stop();
}
