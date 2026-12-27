import '../money/money.dart';

/// Base storage unit for a product.
///
/// Quantities are always stored as integers in the base unit:
/// - [weight]: grams (1 kg = 1000 g)
/// - [volume]: millilitres (1 L = 1000 mL)
/// - [count]: pieces (1 pc = 1)
enum MeasureUnit {
  weight('kg', 'g', 1000),
  volume('L', 'mL', 1000),
  count('pc', 'pc', 1);

  const MeasureUnit(this.rateLabel, this.baseLabel, this.factor);

  /// Label used for pricing & large quantities (`kg`, `L`, `pc`).
  final String rateLabel;

  /// Label used for small base units (`g`, `mL`, `pc`).
  final String baseLabel;

  /// Number of base units in one rate unit (`1000` for kg/L, `1` for pc).
  final int factor;

  static MeasureUnit fromKey(String key) => switch (key) {
    'weight' || 'kg' || 'g' => MeasureUnit.weight,
    'volume' || 'l' || 'L' || 'ml' || 'mL' => MeasureUnit.volume,
    'count' || 'pc' || 'pcs' || 'piece' => MeasureUnit.count,
    _ => MeasureUnit.count,
  };

  String get key => name;
}

/// Computes line total in paise using the single documented half-up rounding rule.
///
/// - For [MeasureUnit.weight]: `(grams * ratePerKgPaise + 500) ~/ 1000`
/// - For [MeasureUnit.volume]: `(ml * ratePerLitrePaise + 500) ~/ 1000`
/// - For [MeasureUnit.count]: `pieces * ratePerPiecePaise`
int calculateLinePaise({
  required int baseQuantity,
  required int ratePaise,
  required MeasureUnit unit,
}) {
  if (unit == MeasureUnit.count) {
    return baseQuantity * ratePaise;
  }
  return roundHalfUpDiv(baseQuantity * ratePaise, unit.factor);
}

/// Computes a human-friendly quantity label (e.g. `3 kg`, `500 g`, `1.5 L`, `4 pc`).
String formatQuantity(int baseQuantity, MeasureUnit unit) {
  if (unit == MeasureUnit.count) {
    return '$baseQuantity pc';
  }
  final abs = baseQuantity.abs();
  final sign = baseQuantity < 0 ? '-' : '';
  if (abs < unit.factor) {
    return '$sign$abs ${unit.baseLabel}';
  }
  final whole = abs ~/ unit.factor;
  final rem = abs % unit.factor;
  if (rem == 0) {
    return '$sign$whole ${unit.rateLabel}';
  }
  if (rem % 100 == 0) {
    return '$sign$whole.${rem ~/ 100} ${unit.rateLabel}';
  }
  if (rem % 10 == 0) {
    return '$sign$whole.${(rem ~/ 10).toString().padLeft(2, '0')} ${unit.rateLabel}';
  }
  return '$sign$whole.${rem.toString().padLeft(3, '0')} ${unit.rateLabel}';
}

/// Formats `qty × rate` for bill rows (e.g. `3 kg × ₹42`, `500 g × ₹360/kg`).
String formatQuantityByRate({
  required int baseQuantity,
  required int ratePaise,
  required MeasureUnit unit,
}) {
  final qtyText = formatQuantity(baseQuantity, unit);
  final showUnitOnRate =
      unit != MeasureUnit.count && baseQuantity.abs() < unit.factor;
  final rateText = showUnitOnRate
      ? formatRate(ratePaise, unit.rateLabel)
      : formatInr(ratePaise);
  return '$qtyText × $rateText';
}

/// Parses a human quantity string (e.g. `3`, `0.5`, `500 g`, `2 kg`, `1 L`, `250 ml`)
/// into integer base units (grams, mL, or pieces).
///
/// If no unit suffix is provided, [defaultUnit]'s rate unit (`kg`/`L`/`pc`) is assumed.
int? parseQuantityToBase(String input, MeasureUnit defaultUnit) {
  final cleaned = input.trim().toLowerCase();
  if (cleaned.isEmpty) return null;
  final match = RegExp(
    r'^(\d+(?:\.\d{1,3})?)\s*(kg|kilo|g|gm|gram|grams|l|ltr|litre|liter|ml|pc|pcs|piece|pieces)?$',
  ).firstMatch(cleaned);
  if (match == null) return null;
  final number = double.tryParse(match.group(1)!);
  if (number == null || number <= 0) return null;
  final suffix = match.group(2);
  final isSmallUnit =
      suffix == 'g' ||
      suffix == 'gm' ||
      suffix == 'gram' ||
      suffix == 'grams' ||
      suffix == 'ml';
  if (defaultUnit == MeasureUnit.count) {
    final rounded = number.round();
    return rounded > 0 ? rounded : null;
  }
  final multiplier = isSmallUnit ? 1 : defaultUnit.factor;
  final base = (number * multiplier).round();
  return base > 0 ? base : null;
}

/// Normalizes a product or customer name for case/whitespace-insensitive matching.
String normalizeSearchText(String text) {
  return text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// Finds the best matching item(s) using exact match, alias match, and substring/fuzzy prefix.
List<T> matchByName<T>({
  required String query,
  required Iterable<T> items,
  required List<String> Function(T item) termsOf,
}) {
  final q = normalizeSearchText(query);
  if (q.isEmpty) return const [];

  final exact = <T>[];
  final startsWith = <T>[];
  final contains = <T>[];

  for (final item in items) {
    final terms = termsOf(item)
        .map(normalizeSearchText)
        .where((t) => t.isNotEmpty)
        .toList();
    if (terms.any((t) => t == q)) {
      exact.add(item);
    } else if (terms.any((t) => t.startsWith(q) || q.startsWith(t))) {
      startsWith.add(item);
    } else if (terms.any((t) => t.contains(q) || q.contains(t))) {
      contains.add(item);
    }
  }

  if (exact.isNotEmpty) return exact;
  if (startsWith.isNotEmpty) return startsWith;
  return contains;
}
