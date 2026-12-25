import 'dart:async';

import '../../features/billing/domain/bill_draft.dart';
import '../errors/app_error.dart';
import '../units/units.dart';
import 'bill_photo_reader.dart';
import 'intent_parser.dart';
import 'speech_to_text.dart';
import 'text_to_speech.dart';
import 'voice_command.dart';

/// Scripted demo transcripts shown in the Voice Debug Panel.
class FakeScenario {
  const FakeScenario({
    required this.id,
    required this.label,
    required this.transcript,
    this.simulatedError,
  });

  final String id;
  final String label;
  final String transcript;
  final VoiceError? simulatedError;
}

const List<FakeScenario> kFakeVoiceScenarios = [
  FakeScenario(
    id: 'full_bill',
    label: '5-item bill (₹1,111)',
    transcript: '3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel',
  ),
  FakeScenario(
    id: 'unclear_qty',
    label: 'Unclear quantity (Jeera)',
    transcript: '5 jeera',
  ),
  FakeScenario(
    id: 'unknown_item',
    label: 'Unknown item / Ask price',
    transcript: '1 kilo sabudana',
  ),
  FakeScenario(
    id: 'ask_price_reply',
    label: 'Reply price (Sabudana ₹95)',
    transcript: 'sabudana 95 rupees per kg',
  ),
  FakeScenario(
    id: 'add_udhaar',
    label: 'Add udhaar (Ramesh ₹200)',
    transcript: 'ramesh 200 udhaar',
  ),
  FakeScenario(
    id: 'record_payment',
    label: 'Payment (Meena ₹300)',
    transcript: 'meena paid 300',
  ),
  FakeScenario(
    id: 'record_expense',
    label: 'Expense (Chai ₹50)',
    transcript: 'chai expense 50',
  ),
  FakeScenario(
    id: 'get_report',
    label: "Today's summary",
    transcript: 'aaj ka hisaab',
  ),
  FakeScenario(
    id: 'get_stock',
    label: 'Check low stock',
    transcript: 'stock cheeni',
  ),
  FakeScenario(
    id: 'too_noisy',
    label: 'Error: Too noisy',
    transcript: '',
    simulatedError: VoiceError(
      VoiceErrorCode.tooNoisy,
      'Could not hear the last item clearly',
    ),
  ),
  FakeScenario(
    id: 'offline',
    label: 'Error: No internet',
    transcript: '',
    simulatedError: VoiceError(
      VoiceErrorCode.offline,
      'No internet · Manual entry',
    ),
  ),
  FakeScenario(
    id: 'mic_off',
    label: 'Error: Mic permission denied',
    transcript: '',
    simulatedError: VoiceError(
      VoiceErrorCode.permissionDenied,
      'Tijori needs microphone permission to create bills by voice.',
    ),
  ),
];

/// Fake streaming [SpeechToText] used in Part 1.
/// Emits partial transcripts gradually so the UI animates identically to live ASR.
class FakeSpeechToText implements SpeechToText {
  final StreamController<TranscriptEvent> _controller =
      StreamController<TranscriptEvent>.broadcast();

  bool _isListening = false;
  Timer? _timer;

  @override
  Stream<TranscriptEvent> get transcripts => _controller.stream;

  @override
  bool get isListening => _isListening;

  @override
  bool get isDemo => true;

  @override
  Future<void> start({String languageCode = 'hi-IN'}) async {
    _isListening = true;
  }

  /// Plays a scripted or typed transcript as streaming partial -> final events.
  Future<void> emitTranscript(String transcript) async {
    _timer?.cancel();
    _isListening = true;
    final words = transcript.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || transcript.trim().isEmpty) {
      _controller.add(
        const SpeechErrorEvent(
          VoiceError(
            VoiceErrorCode.tooNoisy,
            'Could not hear the last item clearly',
          ),
        ),
      );
      _isListening = false;
      return;
    }
    var acc = '';
    for (var i = 0; i < words.length; i++) {
      acc = i == 0 ? words[i] : '$acc ${words[i]}';
      _controller.add(PartialTranscriptEvent(acc));
      await Future<void>.delayed(const Duration(milliseconds: 55));
    }
    _controller.add(FinalTranscriptEvent(transcript.trim()));
    _isListening = false;
  }

  void emitError(VoiceError error) {
    _timer?.cancel();
    _isListening = false;
    _controller.add(SpeechErrorEvent(error));
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _isListening = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}

/// Deterministic offline [IntentParser] for Part 1 demos and tests.
class FakeIntentParser implements IntentParser {
  @override
  bool get isDemo => true;

  @override
  Future<VoiceCommand> parse({
    required String transcript,
    required BillDraft currentDraft,
    String languageCode = 'en',
  }) async {
    final text = transcript.trim();
    final lower = text.toLowerCase();

    if (lower.isEmpty || lower.contains('shor') || lower.contains('noise')) {
      return UnknownCommand(
        rawTranscript: text,
        reason: 'Could not hear clearly. Please repeat.',
      );
    }

    if (lower == 'yes' ||
        lower == 'haan' ||
        lower == 'confirm' ||
        lower == 'save') {
      return ConfirmCommand(rawTranscript: text);
    }
    if (lower == 'no' ||
        lower == 'nahi' ||
        lower == 'cancel' ||
        lower == 'stop') {
      return RejectCommand(rawTranscript: text);
    }
    if (lower.contains('hisaab') ||
        lower.contains('summary') ||
        lower.contains('report')) {
      return GetReportCommand(rawTranscript: text);
    }
    if (lower.contains('order list')) {
      return CreateOrderListCommand(rawTranscript: text);
    }
    if (lower.startsWith('stock') || lower.contains('kitna stock')) {
      final q = lower.replaceFirst(RegExp(r'stock|kitna'), '').trim();
      return GetStockCommand(rawTranscript: text, query: q.isEmpty ? null : q);
    }

    // Expense command: "chai expense 50" or "kharcha 120 bags"
    if (lower.contains('expense') || lower.contains('kharcha')) {
      final amtMatch = RegExp(r'(\d+(?:\.\d{1,2})?)').firstMatch(lower);
      if (amtMatch != null) {
        final paise = (double.parse(amtMatch.group(1)!) * 100).round();
        final title = text
            .replaceAll(
              RegExp(r'expense|kharcha|₹|rs\.?|rupees?', caseSensitive: false),
              '',
            )
            .replaceAll(amtMatch.group(1)!, '')
            .trim();
        return RecordExpenseCommand(
          rawTranscript: text,
          title: title.isEmpty ? 'Shop expense' : _titleCase(title),
          amountPaise: paise,
        );
      }
    }

    // Udhaar command: "ramesh 200 udhaar"
    if (lower.contains('udhaar') || lower.contains('credit')) {
      final amtMatch = RegExp(r'(\d+(?:\.\d{1,2})?)').firstMatch(lower);
      if (amtMatch != null) {
        final paise = (double.parse(amtMatch.group(1)!) * 100).round();
        final name = text
            .replaceAll(
              RegExp(
                r'udhaar|credit|add|₹|rs\.?|rupees?',
                caseSensitive: false,
              ),
              '',
            )
            .replaceAll(amtMatch.group(1)!, '')
            .trim();
        if (name.isNotEmpty) {
          return AddUdhaarCommand(
            rawTranscript: text,
            customerName: _titleCase(name),
            amountPaise: paise,
          );
        }
      }
    }

    // Payment command: "meena paid 300"
    if (lower.contains('paid') ||
        lower.contains('jama') ||
        lower.contains('received')) {
      final amtMatch = RegExp(r'(\d+(?:\.\d{1,2})?)').firstMatch(lower);
      if (amtMatch != null) {
        final paise = (double.parse(amtMatch.group(1)!) * 100).round();
        final name = text
            .replaceAll(
              RegExp(
                r'paid|jama|received|₹|rs\.?|rupees?',
                caseSensitive: false,
              ),
              '',
            )
            .replaceAll(amtMatch.group(1)!, '')
            .trim();
        if (name.isNotEmpty) {
          return RecordPaymentCommand(
            rawTranscript: text,
            customerName: _titleCase(name),
            amountPaise: paise,
          );
        }
      }
    }

    // Price reply for an existing doubtful item: "sabudana 95 rupees per kg"
    final priceReply = RegExp(
      r'^([a-zA-Z\s]+?)\s+(\d+(?:\.\d{1,2})?)\s*(?:rs|₹|rupees?)(?:\s*per\s*(?:kg|kilo|l|litre|pc))?$',
      caseSensitive: false,
    ).firstMatch(text);
    if (priceReply != null) {
      final itemName = priceReply.group(1)!.trim();
      final pricePaise = (double.parse(priceReply.group(2)!) * 100).round();
      return EditDraftCommand(
        rawTranscript: text,
        itemName: itemName,
        unitPricePaise: pricePaise,
      );
    }

    // Comma-separated bill items: e.g. "3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel"
    final segments = text
        .split(RegExp(r',|and|\baur\b', caseSensitive: false))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final parsedItems = <ParsedItemInput>[];
    for (final seg in segments) {
      final item = _parseBillSegment(seg);
      if (item != null) parsedItems.add(item);
    }

    if (parsedItems.isNotEmpty) {
      return CreateBillCommand(rawTranscript: text, items: parsedItems);
    }

    return UnknownCommand(
      rawTranscript: text,
      reason: 'Could not understand "$text". Try "2 kilo aata, 1 litre tel".',
    );
  }

  ParsedItemInput? _parseBillSegment(String segment) {
    final s = segment.trim().toLowerCase();
    // "aadha kilo jeera" -> 500 g
    final halfMatch = RegExp(
      r'^(?:aadha|adha|half)\s+(kilo|kg|litre|liter|l)\s+(.+)$',
    ).firstMatch(s);
    if (halfMatch != null) {
      final unitToken = halfMatch.group(1)!;
      final name = halfMatch.group(2)!.trim();
      final isVolume = unitToken.startsWith('l');
      return ParsedItemInput(
        rawName: name,
        baseQuantity: 500,
        unit: isVolume ? MeasureUnit.volume : MeasureUnit.weight,
      );
    }

    // Explicit quantity + unit + item name: "3 kilo aata", "500 g jeera", "1 litre tel"
    final qtyUnitMatch = RegExp(
      r'^(\d+(?:\.\d{1,3})?)\s*(kg|kilo|g|gm|gram|grams|l|ltr|litre|liter|ml|pc|pcs|piece|pieces)\s+(.+)$',
    ).firstMatch(s);
    if (qtyUnitMatch != null) {
      final numVal = double.parse(qtyUnitMatch.group(1)!);
      final unitToken = qtyUnitMatch.group(2)!;
      final name = qtyUnitMatch.group(3)!.trim();
      final isGramOrMl =
          unitToken == 'g' ||
          unitToken == 'gm' ||
          unitToken == 'gram' ||
          unitToken == 'grams' ||
          unitToken == 'ml';
      final isVol =
          unitToken == 'l' ||
          unitToken == 'ltr' ||
          unitToken == 'litre' ||
          unitToken == 'liter' ||
          unitToken == 'ml';
      final isCount =
          unitToken.startsWith('pc') || unitToken.startsWith('piece');
      final unit = isCount
          ? MeasureUnit.count
          : (isVol ? MeasureUnit.volume : MeasureUnit.weight);
      final baseQty = isCount
          ? numVal.round()
          : (numVal * (isGramOrMl ? 1 : 1000)).round();
      return ParsedItemInput(rawName: name, baseQuantity: baseQty, unit: unit);
    }

    // Ambiguous quantity without unit: "5 jeera" -> ask 500 g or 5 kg?
    final noUnitMatch = RegExp(r'^(\d+)\s+([a-zA-Z\s]+)$').firstMatch(s);
    if (noUnitMatch != null) {
      final n = int.parse(noUnitMatch.group(1)!);
      final name = noUnitMatch.group(2)!.trim();
      if (n == 5 && name.contains('jeera')) {
        return ParsedItemInput(
          rawName: name,
          ambiguousQuantityChoices: const [
            QuantityChoice(
              label: '500 g',
              baseQuantity: 500,
              unit: MeasureUnit.weight,
            ),
            QuantityChoice(
              label: '5 kg',
              baseQuantity: 5000,
              unit: MeasureUnit.weight,
            ),
          ],
        );
      }
      return ParsedItemInput(
        rawName: name,
        ambiguousQuantityChoices: [
          QuantityChoice(
            label: '${n * 100} g',
            baseQuantity: n * 100,
            unit: MeasureUnit.weight,
          ),
          QuantityChoice(
            label: '$n kg',
            baseQuantity: n * 1000,
            unit: MeasureUnit.weight,
          ),
        ],
      );
    }

    return null;
  }

  String _titleCase(String s) {
    return s
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}

/// Fake [TextToSpeech] that records the last spoken phrase for on-screen Demo feedback.
class FakeTextToSpeech implements TextToSpeech {
  bool _speaking = false;
  String lastSpoken = '';

  @override
  bool get isDemo => true;

  @override
  bool get isSpeaking => _speaking;

  @override
  Future<void> speak(String text, {String languageCode = 'hi-IN'}) async {
    _speaking = true;
    lastSpoken = text;
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _speaking = false;
  }

  @override
  Future<void> stop() async {
    _speaking = false;
  }
}

/// Fake [BillPhotoReader] matching Stitch's "New Stock — Supplier Bill #418" screen.
class FakeBillPhotoReader implements BillPhotoReader {
  @override
  bool get isDemo => true;

  @override
  Future<SupplierBillDraft> readSupplierBill({String? imagePath}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const SupplierBillDraft(
      supplierName: 'Shreeji Wholesale',
      billRef: 'Bill #418',
      isDemo: true,
      rows: [
        ParsedStockRow(
          rawName: 'Cheeni',
          baseQuantity: 50000,
          unit: MeasureUnit.weight,
          unitCostPaise: 4100,
        ),
        ParsedStockRow(
          rawName: 'Tel',
          baseQuantity: 30000,
          unit: MeasureUnit.volume,
          unitCostPaise: 14800,
        ),
        ParsedStockRow(
          rawName: 'Aata',
          baseQuantity: 50000,
          unit: MeasureUnit.weight,
          unitCostPaise: 3800,
        ),
      ],
    );
  }
}
