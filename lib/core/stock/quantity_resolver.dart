/// Turns a written quantity ("2 bags", "1 dabba / 5L", "500 g") into the
/// integer base units used for stock (grams, millilitres or pieces).
library;

import '../money/money.dart';
import '../units/units.dart';
import 'scanned_document.dart';

class ResolvedQuantity {
  const ResolvedQuantity(this.baseQuantity, {this.certain = true});

  final int baseQuantity;

  /// False when a unit had to be assumed, so the row should be confirmed.
  final bool certain;
}

typedef _Unit = ({MeasureUnit measure, int multiplier});

const Map<String, _Unit> _units = {
  'kg': (measure: MeasureUnit.weight, multiplier: 1000),
  'kgs': (measure: MeasureUnit.weight, multiplier: 1000),
  'kilo': (measure: MeasureUnit.weight, multiplier: 1000),
  'किलो': (measure: MeasureUnit.weight, multiplier: 1000),
  'કિલો': (measure: MeasureUnit.weight, multiplier: 1000),
  'g': (measure: MeasureUnit.weight, multiplier: 1),
  'gm': (measure: MeasureUnit.weight, multiplier: 1),
  'gms': (measure: MeasureUnit.weight, multiplier: 1),
  'gram': (measure: MeasureUnit.weight, multiplier: 1),
  'grams': (measure: MeasureUnit.weight, multiplier: 1),
  'ग्राम': (measure: MeasureUnit.weight, multiplier: 1),
  'ગ્રામ': (measure: MeasureUnit.weight, multiplier: 1),
  'quintal': (measure: MeasureUnit.weight, multiplier: 100000),
  'qtl': (measure: MeasureUnit.weight, multiplier: 100000),
  'l': (measure: MeasureUnit.volume, multiplier: 1000),
  'lt': (measure: MeasureUnit.volume, multiplier: 1000),
  'ltr': (measure: MeasureUnit.volume, multiplier: 1000),
  'litre': (measure: MeasureUnit.volume, multiplier: 1000),
  'liter': (measure: MeasureUnit.volume, multiplier: 1000),
  'लीटर': (measure: MeasureUnit.volume, multiplier: 1000),
  'લિટર': (measure: MeasureUnit.volume, multiplier: 1000),
  'ml': (measure: MeasureUnit.volume, multiplier: 1),
  'pc': (measure: MeasureUnit.count, multiplier: 1),
  'pcs': (measure: MeasureUnit.count, multiplier: 1),
  'piece': (measure: MeasureUnit.count, multiplier: 1),
  'pieces': (measure: MeasureUnit.count, multiplier: 1),
  'nos': (measure: MeasureUnit.count, multiplier: 1),
  'no': (measure: MeasureUnit.count, multiplier: 1),
  'नग': (measure: MeasureUnit.count, multiplier: 1),
  'નંગ': (measure: MeasureUnit.count, multiplier: 1),
  'dozen': (measure: MeasureUnit.count, multiplier: 12),
  'doz': (measure: MeasureUnit.count, multiplier: 12),
  'दर्जन': (measure: MeasureUnit.count, multiplier: 12),
  'ડઝન': (measure: MeasureUnit.count, multiplier: 12),
};

/// A size such as "5L" or "25 kg" inside a unit or item name.
final RegExp _packSize = RegExp(
  r'(\d+(?:\.\d+)?)\s*(kgs|kg|gms|gm|g|ltr|litre|liter|ml|l)(?![a-z])',
);

_Unit? _lookup(String? unit) {
  if (unit == null) return null;
  return _units[unit.toLowerCase().replaceAll('.', '').trim()];
}

({double size, _Unit unit})? _findPack(String text) {
  final match = _packSize.firstMatch(asciiDigits(text.toLowerCase()));
  if (match == null) return null;
  return (size: double.parse(match.group(1)!), unit: _units[match.group(2)!]!);
}

/// The unit a new product should use, judging from what was written.
MeasureUnit guessMeasureUnit(String? unit, String name) {
  final direct = _lookup(unit);
  if (direct != null) return direct.measure;
  if (unit != null) {
    final pack = _findPack(unit);
    if (pack != null) return pack.unit.measure;
  }
  return _findPack(name.toLowerCase())?.unit.measure ?? MeasureUnit.count;
}

ResolvedQuantity? _whole(double value, {required bool certain}) {
  final rounded = value.round();
  // Stock is stored as a positive 32-bit integer on the server.
  if (rounded <= 0 || rounded > 2000000000) return null;
  return ResolvedQuantity(
    rounded,
    certain: certain && (value - rounded).abs() < 0.001,
  );
}

/// Returns null when the quantity cannot be worked out for [target]; the
/// shopkeeper then has to type it.
ResolvedQuantity? resolveQuantity({
  required double? quantity,
  required String? unit,
  required String name,
  required MeasureUnit target,
}) {
  if (quantity == null || quantity <= 0) return null;

  final direct = _lookup(unit);
  if (direct != null) {
    if (direct.measure == target) {
      return _whole(quantity * direct.multiplier, certain: true);
    }
    // "1 kg" of a packaged item counted in pieces: ambiguous on purpose.
    return null;
  }

  // Containers (bag, dabba, box...) need a pack size, from the unit or name.
  final pack = (unit == null ? null : _findPack(unit)) ??
      (unit == null ? null : _findPack(name));
  if (pack != null && pack.unit.measure == target) {
    return _whole(quantity * pack.size * pack.unit.multiplier, certain: true);
  }

  if (target == MeasureUnit.count) {
    return _whole(quantity, certain: unit == null ? false : true);
  }
  if (unit == null) {
    return _whole(quantity * target.factor, certain: false);
  }
  return null;
}

/// Cost per kg/L/piece that reproduces [lineAmountPaise] for [baseQuantity].
int unitCostFromAmount({
  required int lineAmountPaise,
  required int baseQuantity,
  required MeasureUnit unit,
}) => roundHalfUpDiv(lineAmountPaise * unit.factor, baseQuantity);
