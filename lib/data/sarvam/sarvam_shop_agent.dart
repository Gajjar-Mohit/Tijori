import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/logging/logger.dart';
import '../../core/voice/shop_agent.dart';
import 'sarvam_key_storage.dart';

/// Sends one spoken sentence to Sarvam 105B.
class SarvamShopAgent {
  SarvamShopAgent({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  /// Null when the service could not be reached or replied with nonsense.
  Future<List<AgentAction>?> understand(
    String transcript,
    AgentContext context,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('https://api.sarvam.ai/v1/chat/completions'),
            headers: {
              'api-subscription-key': apiKey,
              'content-type': 'application/json',
            },
            body: jsonEncode(shopAgentRequest(transcript, context)),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        AppLogger.warn('ShopAgent', 'HTTP ${response.statusCode}');
        return null;
      }
      return parseAgentResponse(utf8.decode(response.bodyBytes));
    } catch (e) {
      AppLogger.warn('ShopAgent', 'Request failed: ${e.runtimeType}');
      return null;
    }
  }

  void dispose() => _client.close();
}

/// Null without a Sarvam key; the on-device parser is used instead.
final shopAgentProvider = Provider<SarvamShopAgent?>((ref) {
  final key = ref.watch(sarvamApiKeyProvider);
  if (key == null || key.isEmpty) return null;
  final agent = SarvamShopAgent(apiKey: key);
  ref.onDispose(agent.dispose);
  return agent;
});
