import '../../features/billing/domain/bill_draft.dart';
import 'voice_command.dart';

/// Maps a raw transcript plus the current draft context into one typed [VoiceCommand].
///
/// Part 2 plugs in Sarvam AI tool-calling behind this interface.
abstract interface class IntentParser {
  bool get isDemo;

  Future<VoiceCommand> parse({
    required String transcript,
    required BillDraft currentDraft,
    String languageCode = 'en',
  });
}
