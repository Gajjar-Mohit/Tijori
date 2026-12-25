import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bill_photo_reader.dart';
import 'command_validator.dart';
import 'fake_voice_services.dart';
import 'intent_parser.dart';
import 'speech_to_text.dart';
import 'text_to_speech.dart';

/// Voice dependency injection seam.
///
/// Part 2 (Sarvam AI) ONLY overrides these providers — no screen or controller
/// changes required.
final speechToTextProvider = Provider<SpeechToText>((ref) {
  final fake = FakeSpeechToText();
  ref.onDispose(fake.dispose);
  return fake;
});

final intentParserProvider = Provider<IntentParser>((ref) {
  return FakeIntentParser();
});

final textToSpeechProvider = Provider<TextToSpeech>((ref) {
  return FakeTextToSpeech();
});

final billPhotoReaderProvider = Provider<BillPhotoReader>((ref) {
  return FakeBillPhotoReader();
});

final commandValidatorProvider = Provider<CommandValidator>((ref) {
  return CommandValidator();
});
