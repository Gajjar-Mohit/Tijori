import '../../../core/stock/product_matcher.dart';
import '../../../core/stock/quantity_resolver.dart';
import '../../../core/stock/scanned_document.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';

/// One editable row on the review screen.
class IntakeRow {
  IntakeRow({required this.line, required this.unit});

  /// Builds a row from a read line, matching it against the [catalog].
  factory IntakeRow.from(ScannedLine line, List<Product> catalog) {
    final match = matchProduct<Product>(
      query: line.name,
      items: catalog,
      termsOf: (p) => [p.name, ...p.aliases.split(',')],
    );
    final row = IntakeRow(
      line: line,
      unit: guessMeasureUnit(line.unit, line.name),
    );
    row.assign(match?.item);
    row.confirmed = match?.isExact ?? false;
    return row;
  }

  final ScannedLine line;

  /// Existing product, or null to create one named after the line.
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

  void assign(Product? value) {
    product = value;
    if (value != null) unit = MeasureUnit.fromKey(value.unitKey);
    final resolved = resolveQuantity(
      quantity: line.quantity,
      unit: line.unit,
      name: line.name,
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

  /// Why this row cannot be saved yet, or null when it is ready.
  String? get problem {
    if (skipped) return null;
    if (baseQuantity == null) return 'Enter the quantity';
    if (product == null && sellingPricePaise == null) {
      return 'New item: set a selling price';
    }
    if (!confirmed) return 'Check this item';
    return null;
  }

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
