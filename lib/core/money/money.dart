/// Money utilities for Tijori.
///
/// All monetary values are stored and calculated in integer paise (₹1 = 100 paise).
/// Rounding rule (single rule across the entire app):
/// **Round half up** for positive values: `(numerator + denominator ~/ 2) ~/ denominator`.
/// For negative values, round half away from zero: `-((-numerator + denominator ~/ 2) ~/ denominator)`.
library;

/// Rounds `numerator / denominator` to the nearest integer using half-away-from-zero.
///
/// Throws [ArgumentError] if [denominator] is zero or negative.
int roundHalfUpDiv(int numerator, int denominator) {
  if (denominator <= 0) {
    throw ArgumentError.value(denominator, 'denominator', 'Must be positive');
  }
  if (numerator >= 0) {
    return (numerator + (denominator ~/ 2)) ~/ denominator;
  }
  return -((-numerator + (denominator ~/ 2)) ~/ denominator);
}

/// Formats integer [paise] using Indian digit grouping (e.g. `₹1,23,456`).
///
/// Whole rupee amounts omit `.00` unless [alwaysShowPaise] is true.
/// Negative amounts use a leading minus sign before the rupee symbol (`-₹1,234`).
String formatInr(int paise, {bool alwaysShowPaise = false}) {
  final negative = paise < 0;
  final abs = paise.abs();
  final rupees = abs ~/ 100;
  final remPaise = abs % 100;
  final grouped = _formatIndianInt(rupees);
  final sign = negative ? '-' : '';
  if (remPaise == 0 && !alwaysShowPaise) {
    return '$sign₹$grouped';
  }
  final frac = remPaise.toString().padLeft(2, '0');
  return '$sign₹$grouped.$frac';
}

/// Formats a rupee rate label such as `₹42/kg` or `₹155/L`.
String formatRate(int ratePaise, String unitSuffix) {
  return '${formatInr(ratePaise)}/$unitSuffix';
}

/// Parses a user-entered rupee string (e.g. `1200`, `42.5`, `₹1,111.50`) into paise.
///
/// Returns `null` if invalid or empty.
int? parseRupeesToPaise(String input) {
  final cleaned = input.replaceAll('₹', '').replaceAll(',', '').trim();
  if (cleaned.isEmpty) return null;
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
  if (match == null) return null;
  final negative = match.group(1) == '-';
  final whole = int.parse(match.group(2)!);
  final fracRaw = match.group(3) ?? '';
  final frac = int.parse(fracRaw.padRight(2, '0'));
  final total = whole * 100 + frac;
  return negative ? -total : total;
}

String _formatIndianInt(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return digits;
  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) {
    groups.insert(0, rest);
  }
  return '${groups.join(',')},$lastThree';
}

/// Computes change due in paise (`received - total`).
int computeChangePaise({required int totalPaise, required int receivedPaise}) {
  return receivedPaise - totalPaise;
}
