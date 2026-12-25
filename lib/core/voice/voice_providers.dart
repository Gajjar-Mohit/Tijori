import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/sarvam/sarvam_intent_parser.dart';
import '../../data/sarvam/sarvam_key_storage.dart';
import '../../data/sarvam/sarvam_stt_service.dart';
import 'bill_photo_reader.dart';
import 'command_validator.dart';
import 'fake_voice_services.dart';
import 'intent_parser.dart';
import 'speech_to_text.dart';
import 'text_to_speech.dart';

/// Voice dependency injection seam.
///
/// Uses real Sarvam AI (`saaras:v4`) whenever the user saves their API key
/// in Settings (stored strictly in secure storage). Falls back to fakes for
/// automated tests and keyless local runs so credits are never wasted.
final speechToTextProvider = Provider<SpeechToText>((ref) {
  final apiKey = ref.watch(sarvamApiKeyProvider);
  if (apiKey != null && apiKey.isNotEmpty) {
    final sarvam = SarvamSpeechToText(apiKey: apiKey);
    ref.onDispose(sarvam.dispose);
    return sarvam;
  }
  final fake = FakeSpeechToText();
  ref.onDispose(fake.dispose);
  return fake;
});

final intentParserProvider = Provider<IntentParser>((ref) {
  final apiKey = ref.watch(sarvamApiKeyProvider);
  if (apiKey == null || apiKey.isEmpty) return FakeIntentParser();
  final parser = SarvamIntentParser(apiKey: apiKey, local: FakeIntentParser());
  ref.onDispose(parser.dispose);
  return parser;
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
