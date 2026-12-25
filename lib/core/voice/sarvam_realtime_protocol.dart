import 'dart:convert';

import '../errors/app_error.dart';

/// Wire format of Sarvam's realtime speech-to-text WebSocket.
/// Matches the official `sarvamai` SDK types.

/// 100 ms of 16 kHz mono PCM16. The server rejects frames over 16,000 bytes.
const int kSarvamChunkBytes = 3200;

Uri sarvamRealtimeUri({
  String base = 'wss://api.sarvam.ai/speech-to-text-realtime/ws',
  String languageCode = 'auto',
}) {
  return Uri.parse(base).replace(
    queryParameters: {
      'model': 'saaras:v4',
      'language_code': languageCode,
      // Partials are plain transcription; `mode` applies to finals only.
      'mode': 'translit',
      'stream_type': 'fast',
      'sample_rate': '16000',
      'encoding': 'linear16',
      'silence_duration_ms': '700',
    },
  );
}

String sarvamAudioMessage(List<int> pcm) =>
    jsonEncode({'event': 'audio_input', 'audio': base64Encode(pcm)});

const String kSarvamEndMessage = '{"event":"end"}';

sealed class SarvamServerMessage {
  const SarvamServerMessage();
}

final class SarvamPartial extends SarvamServerMessage {
  const SarvamPartial(this.text);
  final String text;
}

final class SarvamFinal extends SarvamServerMessage {
  const SarvamFinal(this.text);
  final String text;
}

final class SarvamSessionEnd extends SarvamServerMessage {
  const SarvamSessionEnd();
}

final class SarvamFailure extends SarvamServerMessage {
  const SarvamFailure(this.error);
  final VoiceError error;
}

/// Returns null for messages the app does not act on.
SarvamServerMessage? decodeSarvamMessage(Object? raw) {
  if (raw is! String) return null;
  final Object? json;
  try {
    json = jsonDecode(raw);
  } on FormatException {
    return null;
  }
  if (json is! Map<String, dynamic>) return null;

  final text = json['text'];
  switch (json['event']) {
    case 'transcript.partial':
      return text is String ? SarvamPartial(text) : null;
    case 'transcript.final':
      return text is String ? SarvamFinal(text) : null;
    case 'session.end':
      return const SarvamSessionEnd();
    case 'error':
      if (json['is_fatal'] != true) return null;
      return SarvamFailure(_toVoiceError(json['status_code']));
  }
  return null;
}

VoiceError _toVoiceError(Object? status) {
  final message = switch (status) {
    401 || 403 => 'Sarvam API key was rejected. Check Settings -> Sarvam AI.',
    402 => 'Sarvam credits exhausted. Add credits or use manual entry.',
    408 => 'Mic was idle. Tap the dial to start again.',
    429 => 'Too many requests. Wait a moment and try again.',
    _ => 'Sarvam voice service error. Tap the dial to retry.',
  };
  return VoiceError(VoiceErrorCode.unknown, message);
}
