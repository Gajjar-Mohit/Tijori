import '../units/units.dart';

/// Spoken filler words, postpositions, and bare unit/container tokens that must
/// never become bill item names by themselves or stick to the edges of an item.
const Set<String> kSpokenFillerAndUnitWords = {
  // Hindi / Hinglish / Gujarati fillers & postpositions
  'wala',
  'wali',
  'wale',
  'vaala',
  'vaali',
  'vaale',
  'valo',
  'ka',
  'ki',
  'ke',
  'ko',
  'se',
  'me',
  'mein',
  'par',
  'pe',
  'bhi',
  'toh',
  'to',
  'hai',
  'hain',
  'tha',
  'thi',
  'ho',
  'ji',
  'bhai',
  'bhaiya',
  'sir',
  'madam',
  'de',
  'do',
  'dena',
  'dedo',
  'dijiye',
  'lao',
  'laao',
  'rakh',
  'rakho',
  'banao',
  'chahiye',
  'chahie',
  'muje',
  'mujhe',
  'hume',
  'humko',
  'apna',
  'aap',
  'aapo',
  'banavo',
  'jovo',
  'ne',
  'no',
  'nu',
  'ni',
  'na',
  'ma',
  'ane',
  'aur',
  'ya',
  'uh',
  'um',
  'umm',
  'hmm',
  'acha',
  'achha',
  'theek',
  'thik',
  'bas',
  'ok',
  'okay',
  // English fillers & articles
  'please',
  'pls',
  'plz',
  'give',
  'want',
  'need',
  'add',
  'put',
  'make',
  'bill',
  'and',
  'or',
  'the',
  'a',
  'an',
  'of',
  'for',
  'with',
  'in',
  'on',
  'from',
  'size',
  // Bare unit & container words
  'kg',
  'kgs',
  'kilo',
  'kilos',
  'kilogram',
  'kilograms',
  'g',
  'gm',
  'gms',
  'gram',
  'grams',
  'l',
  'lt',
  'ltr',
  'litre',
  'liter',
  'litres',
  'liters',
  'ml',
  'pc',
  'pcs',
  'piece',
  'pieces',
  'nag',
  'nos',
  'pack',
  'packs',
  'packet',
  'packets',
  'pkt',
  'pkts',
  'box',
  'boxes',
  'carton',
  'cartons',
  'cartoon',
  'cartoons',
  'bag',
  'bags',
  'bottle',
  'bottles',
  'btl',
  'can',
  'cans',
  'pouch',
  'pouches',
  'dabba',
  'dabbe',
  'tin',
  'tins',
  'jar',
  'jars',
  'dozen',
  'doz',
};

/// Trims leading/trailing filler, postposition, and bare unit/container words
/// from a spoken item name. Returns `null` when nothing meaningful remains
/// (e.g. `"pack wala"`, `"ka pack"`, `"wala"`, `"kg"`).
String? cleanSpokenItemName(String raw) {
  final tokens = raw
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .split(' ')
      .where((t) => t.isNotEmpty)
      .toList();

  bool isNoise(String token) {
    final cleaned = token.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9\u0900-\u0DFF]'),
      '',
    );
    if (cleaned.isEmpty) return true;
    if (RegExp(r'^\d+$').hasMatch(cleaned)) return true;
    return kSpokenFillerAndUnitWords.contains(cleaned);
  }

  while (tokens.isNotEmpty && isNoise(tokens.first)) {
    tokens.removeAt(0);
  }
  while (tokens.isNotEmpty && isNoise(tokens.last)) {
    tokens.removeLast();
  }
  if (tokens.isEmpty) return null;

  // Reject if every remaining token is still filler/unit/number.
  if (tokens.every(isNoise)) return null;

  final result = tokens.join(' ').trim();
  final letters = result.replaceAll(RegExp(r'[^a-zA-Z\u0900-\u0DFF]'), '');
  if (letters.length < 2) return null;
  return result;
}

/// A single item extracted from voice or text before validation/matching.
class ParsedItemInput {
  const ParsedItemInput({
    required this.rawName,
    this.baseQuantity,
    this.unit,
    this.unitPricePaise,
    this.ambiguousQuantityChoices = const [],
  });

  final String rawName;
  final int? baseQuantity;
  final MeasureUnit? unit;
  final int? unitPricePaise;

  /// When the speaker's quantity/unit is ambiguous (e.g. `500 g` vs `5 kg`),
  /// the parser proposes two choices to ask the shopkeeper.
  final List<QuantityChoice> ambiguousQuantityChoices;
}

class QuantityChoice {
  const QuantityChoice({
    required this.label,
    required this.baseQuantity,
    required this.unit,
  });

  final String label;
  final int baseQuantity;
  final MeasureUnit unit;
}

class ParsedStockRow {
  const ParsedStockRow({
    required this.rawName,
    required this.baseQuantity,
    required this.unit,
    required this.unitCostPaise,
  });

  final String rawName;
  final int baseQuantity;
  final MeasureUnit unit;
  final int unitCostPaise;
}

/// Sealed command emitted by [IntentParser].
///
/// Matches the exact contract specified in the Tijori Part 1 architecture:
/// createBill, editDraft, addStock, recordExpense, recordPayment, addUdhaar,
/// getReport, getStock, createOrderList, confirm, reject, unknown.
sealed class VoiceCommand {
  const VoiceCommand({required this.rawTranscript});

  final String rawTranscript;
}

final class CreateBillCommand extends VoiceCommand {
  const CreateBillCommand({
    required super.rawTranscript,
    required this.items,
    this.cashReceivedPaise,
    this.customerName,
  });

  final List<ParsedItemInput> items;
  final int? cashReceivedPaise;
  final String? customerName;
}

final class EditDraftCommand extends VoiceCommand {
  const EditDraftCommand({
    required super.rawTranscript,
    required this.itemName,
    this.baseQuantity,
    this.unit,
    this.unitPricePaise,
    this.remove = false,
  });

  final String itemName;
  final int? baseQuantity;
  final MeasureUnit? unit;
  final int? unitPricePaise;
  final bool remove;
}

final class AddStockCommand extends VoiceCommand {
  const AddStockCommand({
    required super.rawTranscript,
    required this.rows,
    this.supplierName,
  });

  final List<ParsedStockRow> rows;
  final String? supplierName;
}

final class RecordExpenseCommand extends VoiceCommand {
  const RecordExpenseCommand({
    required super.rawTranscript,
    required this.title,
    required this.amountPaise,
    this.category = 'Shop',
  });

  final String title;
  final int amountPaise;
  final String category;
}

final class RecordPaymentCommand extends VoiceCommand {
  const RecordPaymentCommand({
    required super.rawTranscript,
    required this.customerName,
    required this.amountPaise,
  });

  final String customerName;
  final int amountPaise;
}

final class AddUdhaarCommand extends VoiceCommand {
  const AddUdhaarCommand({
    required super.rawTranscript,
    required this.customerName,
    required this.amountPaise,
    this.note,
  });

  final String customerName;
  final int amountPaise;
  final String? note;
}

final class GetReportCommand extends VoiceCommand {
  const GetReportCommand({required super.rawTranscript});
}

final class GetStockCommand extends VoiceCommand {
  const GetStockCommand({required super.rawTranscript, this.query});

  final String? query;
}

final class CreateOrderListCommand extends VoiceCommand {
  const CreateOrderListCommand({required super.rawTranscript});
}

final class ConfirmCommand extends VoiceCommand {
  const ConfirmCommand({required super.rawTranscript});
}

final class RejectCommand extends VoiceCommand {
  const RejectCommand({required super.rawTranscript});
}

final class UnknownCommand extends VoiceCommand {
  const UnknownCommand({required super.rawTranscript, required this.reason});

  final String reason;
}
