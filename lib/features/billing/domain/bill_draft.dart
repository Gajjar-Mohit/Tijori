import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/voice_command.dart';
import '../../../data/repositories/shop_repository.dart';

/// Payment mode for a bill draft.
enum PaymentMode {
  cash('cash', 'Cash'),
  upi('upi', 'UPI'),
  udhaar('udhaar', 'Udhaar');

  const PaymentMode(this.key, this.label);
  final String key;
  final String label;
}

/// Resolution question shown on a doubtful bill row.
enum DoubtKind { quantityOrUnit, missingPrice, ambiguousItem }

class DraftDoubt {
  const DraftDoubt({
    required this.kind,
    required this.question,
    this.choices = const [],
    this.priceChoicesPaise = const [],
    this.itemChoices = const [],
  });

  final DoubtKind kind;
  final String question;
  final List<QuantityChoice> choices;
  final List<int> priceChoicesPaise;
  final List<ProductChoice> itemChoices;
}

class ProductChoice {
  const ProductChoice({
    required this.productId,
    required this.name,
    required this.unit,
    required this.sellingPricePaise,
    this.costPricePaise,
  });

  final String productId;
  final String name;
  final MeasureUnit unit;
  final int sellingPricePaise;
  final int? costPricePaise;
}

/// A single line inside an active (unsaved) bill draft.
class DraftBillLine {
  const DraftBillLine({
    required this.lineId,
    this.productId,
    required this.name,
    required this.unit,
    required this.baseQuantity,
    required this.unitPricePaise,
    this.costPricePaise,
    this.doubt,
  });

  final String lineId;
  final String? productId;
  final String name;
  final MeasureUnit unit;
  final int baseQuantity;

  /// `0` means price is missing and must be asked before saving.
  final int unitPricePaise;
  final int? costPricePaise;
  final DraftDoubt? doubt;

  bool get hasDoubt => doubt != null || unitPricePaise <= 0;

  int get lineTotalPaise {
    if (unitPricePaise <= 0) return 0;
    return calculateLinePaise(
      baseQuantity: baseQuantity,
      ratePaise: unitPricePaise,
      unit: unit,
    );
  }

  DraftBillLine copyWith({
    String? productId,
    String? name,
    MeasureUnit? unit,
    int? baseQuantity,
    int? unitPricePaise,
    int? costPricePaise,
    DraftDoubt? doubt,
    bool clearDoubt = false,
  }) {
    return DraftBillLine(
      lineId: lineId,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      baseQuantity: baseQuantity ?? this.baseQuantity,
      unitPricePaise: unitPricePaise ?? this.unitPricePaise,
      costPricePaise: costPricePaise ?? this.costPricePaise,
      doubt: clearDoubt ? null : (doubt ?? this.doubt),
    );
  }

  BillItemInput toItemInput() {
    return BillItemInput(
      productId: productId,
      productName: name,
      unit: unit,
      baseQuantity: baseQuantity,
      unitPricePaise: unitPricePaise,
      costPricePaise: costPricePaise,
    );
  }
}

/// Immutable active bill draft kept in memory until explicitly confirmed & saved.
class BillDraft {
  const BillDraft({
    required this.idempotencyKey,
    this.lines = const [],
    this.paymentMode = PaymentMode.cash,
    this.cashReceivedPaise = 0,
    this.customerId,
    this.customerName,
    this.lastTranscript = '',
  });

  final String idempotencyKey;
  final List<DraftBillLine> lines;
  final PaymentMode paymentMode;
  final int cashReceivedPaise;
  final String? customerId;
  final String? customerName;
  final String lastTranscript;

  int get totalPaise => lines.fold(0, (sum, l) => sum + l.lineTotalPaise);
  int get doubtCount => lines.where((l) => l.hasDoubt).length;
  bool get hasDoubts => doubtCount > 0;
  bool get canSave =>
      lines.isNotEmpty &&
      !hasDoubts &&
      (paymentMode != PaymentMode.udhaar || customerId != null) &&
      (paymentMode != PaymentMode.cash ||
          cashReceivedPaise == 0 ||
          cashReceivedPaise >= totalPaise);

  int get changePaise {
    if (paymentMode != PaymentMode.cash || cashReceivedPaise <= 0) return 0;
    return computeChangePaise(
      totalPaise: totalPaise,
      receivedPaise: cashReceivedPaise,
    );
  }

  BillDraft copyWith({
    String? idempotencyKey,
    List<DraftBillLine>? lines,
    PaymentMode? paymentMode,
    int? cashReceivedPaise,
    String? customerId,
    String? customerName,
    bool clearCustomer = false,
    String? lastTranscript,
  }) {
    return BillDraft(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      lines: lines ?? this.lines,
      paymentMode: paymentMode ?? this.paymentMode,
      cashReceivedPaise: cashReceivedPaise ?? this.cashReceivedPaise,
      customerId: clearCustomer ? null : (customerId ?? this.customerId),
      customerName: clearCustomer ? null : (customerName ?? this.customerName),
      lastTranscript: lastTranscript ?? this.lastTranscript,
    );
  }
}
