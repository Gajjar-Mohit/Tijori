import '../../../core/money/money.dart';
import '../../../core/stock/product_matcher.dart';
import '../../../core/stock/quantity_resolver.dart';
import '../../../core/stock/scanned_document.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';

/// One editable row on the review screen.
class IntakeRow {
  IntakeRow({required this.line, required this.unit}) : name = line.name;

  /// Builds a row from a read line, matching it against the [catalog].
  factory IntakeRow.from(ScannedLine line, List<Product> catalog) {
    final match = matchProduct<Product>(
      query: line.name,
      items: catalog,
      termsOf: (p) => [p.name, ...p.aliases.split(',')],
      secondaryTermsOf: (p) =>
          commonScriptAliasesFor([p.name, ...p.aliases.split(',')]),
    );
    final row = IntakeRow(
      line: line,
      unit: guessMeasureUnit(line.unit, line.name),
    );
    row.sellingPricePaise = line.sellingPricePaise;
    row.assign(match?.item);
    row.confirmed =
        (match?.isExact ?? false) && !row.looksCompound && !row.lowConfidence;
    return row;
  }

  final ScannedLine line;

  /// Editable display/new-product name (initialized from [line.name]).
  String name;

  /// Existing product, or null to create one named after [name].
  Product? product;
  MeasureUnit unit;
  int? baseQuantity;

  /// Cost per kg, litre or piece. Null means "price not known yet".
  int? unitCostPaise;

  /// Required only when a new product is created.
  int? sellingPricePaise;
  bool confirmed = false;
  bool skipped = false;
  bool fromLastPrice = false;
  bool assumedUnit = false;

  /// Whether this row still names two or more items joined by "and"/"और"/"અને".
  bool get looksCompound =>
      product == null && splitCompoundName(name).length >= 2;

  /// Whether the document reader flagged low confidence on this item.
  bool get lowConfidence => line.confidence != null && line.confidence! < 0.7;

  /// Non-blocking sanity check for unusually high per-kg/L cost (e.g. ₹10,000/kg
  /// when a compound line or wrong unit was read).
  bool get suspiciousCost =>
      unitCostPaise != null &&
      unit != MeasureUnit.count &&
      unitCostPaise! > 200000;

  void assign(Product? value) {
    product = value;
    if (value != null) unit = MeasureUnit.fromKey(value.unitKey);
    final resolved = resolveQuantity(
      quantity: line.quantity,
      unit: line.unit,
      name: name,
      target: unit,
    );
    baseQuantity = resolved?.baseQuantity;
    assumedUnit = resolved != null && !resolved.certain;
    fromLastPrice = false;
    final amount =
        line.amountPaise ??
        (line.ratePaise == null || line.quantity == null
            ? null
            : (line.ratePaise! * line.quantity!).round());
    final quantity = baseQuantity;
    if (amount != null && quantity != null) {
      final cost = unitCostFromAmount(
        lineAmountPaise: amount,
        baseQuantity: quantity,
        unit: unit,
      );
      unitCostPaise = cost > 0 ? cost : null;
    } else {
      final last = value?.costPricePaise;
      unitCostPaise = last != null && last > 0 ? last : null;
      fromLastPrice = unitCostPaise != null;
    }
  }

  /// Splits a compound line (e.g. "पोहा और रवा") into separate unconfirmed rows
  /// without guessing how any shared quantity or amount should be divided.
  List<IntakeRow> splitCompound(List<Product> catalog) {
    final parts = splitCompoundName(name);
    if (parts.length < 2) return [this];
    final hintParts = <String>[
      name,
      if (baseQuantity != null) formatQuantity(baseQuantity!, unit),
      if (line.amountPaise != null) formatInr(line.amountPaise!),
    ];
    final hint = 'Original line: ${hintParts.join(' · ')}';
    return [
      for (final part in parts)
        IntakeRow.from(
          ScannedLine(
            name: part,
            unit: line.unit,
            rawText: line.rawText ?? name,
            hint: hint,
          ),
          catalog,
        ),
    ];
  }

  /// Why this row cannot be saved yet, or null when it is ready.
  String? get problem {
    if (skipped) return null;
    if (looksCompound) return '2 items on one line — tap Split';
    if (baseQuantity == null) return 'Enter the quantity';
    if (!confirmed) return 'Check this item';
    return null;
  }

  /// True when a brand-new product has no selling price yet (allowed: user
  /// can fill it later while creating a bill).
  bool get sellingPricePending => product == null && sellingPricePaise == null;

  /// Priced rows need a line total above zero.
  bool get isPriced =>
      unitCostPaise != null &&
      baseQuantity != null &&
      calculateLinePaise(
            baseQuantity: baseQuantity!,
            ratePaise: unitCostPaise!,
            unit: unit,
          ) >
          0;

  int get totalPaise => !isPriced
      ? 0
      : calculateLinePaise(
          baseQuantity: baseQuantity!,
          ratePaise: unitCostPaise!,
          unit: unit,
        );

  /// Whether the written amount disagrees with rate × quantity by over 2%.
  bool get amountMismatch {
    final amount = line.amountPaise;
    final rate = line.ratePaise;
    final quantity = line.quantity;
    if (amount == null || rate == null || quantity == null) return false;
    return (rate * quantity - amount).abs() > amount * 0.02;
  }
}
