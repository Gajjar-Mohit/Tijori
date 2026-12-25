# Sarvam AI Clients (Part 2 Placeholder)

Part 1 makes **no Sarvam AI calls** and includes no microphone or network-streaming packages.

Part 2 plugs in Sarvam AI implementations here for:
- `SpeechToText` (streaming ASR in Hindi/Gujarati/English)
- `IntentParser` (LLM tool-calling into `VoiceCommand`)
- `TextToSpeech` (spoken confirmations & daily hisaab)
- `BillPhotoReader` (OCR / vision supplier-bill extraction)

Swap only the Riverpod providers in `lib/core/voice/voice_providers.dart` — screens and controllers stay unchanged.
