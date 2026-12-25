import '../units/units.dart';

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
