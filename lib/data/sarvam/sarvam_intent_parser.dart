import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/logging/logger.dart';
import '../../core/voice/intent_parser.dart';
import '../../core/voice/sarvam_tool_call.dart';
import '../../core/voice/voice_command.dart';
import '../../features/billing/domain/bill_draft.dart';

/// Tries the free local parser first and asks Sarvam 105B only when it fails.
class SarvamIntentParser implements IntentParser {
  SarvamIntentParser({
    required this._apiKey,
    required this._local,
    http.Client? client,
  }) : _client = client ?? http.Client();

  static final Uri _endpoint = Uri.parse(
    'https://api.sarvam.ai/v1/chat/completions',
  );

  final String _apiKey;
  final IntentParser _local;
  final http.Client _client;

  @override
  bool get isDemo => false;

  @override
  Future<VoiceCommand> parse({
    required String transcript,
    required BillDraft currentDraft,
    String languageCode = 'en',
  }) async {
    final local = await _local.parse(
      transcript: transcript,
      currentDraft: currentDraft,
      languageCode: languageCode,
    );
    // Very short fragments are noise; do not spend credits on them.
    if (local is! UnknownCommand || transcript.trim().length < 5) return local;

    try {
      final response = await _client
          .post(
            _endpoint,
            headers: {
              'api-subscription-key': _apiKey,
              'content-type': 'application/json',
            },
            body: jsonEncode(sarvamBillRequest(transcript)),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        AppLogger.warn('SarvamIntent', 'HTTP ${response.statusCode}');
        return local;
      }
      return sarvamBillCommand(utf8.decode(response.bodyBytes), transcript) ??
          local;
    } catch (e) {
      AppLogger.warn('SarvamIntent', 'Request failed: ${e.runtimeType}');
      return local;
    }
  }

  void dispose() => _client.close();
}
