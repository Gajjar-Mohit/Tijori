/// A supplier bill, parchi or price list as read from a photo or file.
///
/// Every field is optional: a handwritten note often has no price, no total and
/// sometimes no quantity. Missing values stay null and are never guessed.
library;

class ScannedLine {
  const ScannedLine({
    required this.name,
    this.quantity,
    this.unit,
    this.ratePaise,
    this.amountPaise,
  });

  final String name;
  final double? quantity;
  final String? unit;
  final int? ratePaise;
  final int? amountPaise;
}

class ScannedDocument {
  const ScannedDocument({
    this.supplierName,
    this.billRef,
    this.totalPaise,
    required this.lines,
  });

  final String? supplierName;
  final String? billRef;
  final int? totalPaise;
  final List<ScannedLine> lines;

  /// Builds a document from the `result` object of a Sarvam Extract job.
  factory ScannedDocument.fromExtractResult(Map<String, dynamic> result) {
    final lines = <ScannedLine>[];
    final items = result['items'];
    if (items is List) {
      for (final item in items) {
        if (item is! Map) continue;
        final name = cleanText(item['name']);
        if (name == null) continue;
        var quantity = parseNumber(item['quantity']);
        var unit = cleanText(item['unit']);
        // "5kg" typed into the quantity field still carries its unit.
        unit ??= unitSuffix(item['quantity']);
        if (quantity != null && quantity <= 0) quantity = null;
        lines.add(
          ScannedLine(
            name: name,
            quantity: quantity,
            unit: unit,
            ratePaise: parsePaise(item['rate']),
            amountPaise: parsePaise(item['amount']),
          ),
        );
      }
    }
    return ScannedDocument(
      supplierName: cleanText(result['supplier_name']),
      billRef: cleanText(result['bill_number']),
      totalPaise: parsePaise(result['bill_total']),
      lines: lines,
    );
  }
}

String? cleanText(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
}

/// Converts Devanagari and Gujarati digits to ASCII.
String asciiDigits(String input) {
  final out = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0966 && rune <= 0x096F) {
      out.writeCharCode(0x30 + rune - 0x0966);
    } else if (rune >= 0x0AE6 && rune <= 0x0AEF) {
      out.writeCharCode(0x30 + rune - 0x0AE6);
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// Reads the first number in [value], ignoring currency signs and commas.
double? parseNumber(Object? value) {
  if (value is num) return value.isFinite ? value.toDouble() : null;
  if (value == null) return null;
  final text = asciiDigits(value.toString()).replaceAll(',', '');
  final match = RegExp(r'\d+(\.\d+)?').firstMatch(text);
  return match == null ? null : double.parse(match.group(0)!);
}

/// Positive rupee value in paise, or null. Zero counts as "no price".
int? parsePaise(Object? value) {
  final number = parseNumber(value);
  if (number == null || number <= 0 || number > 1e10) return null;
  return (number * 100).round();
}

/// The text following a number, e.g. `kg` in `5 kg`.
String? unitSuffix(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'\d\s*([^\d\s.,/][^\d,/]*)$').firstMatch(value.trim());
  return cleanText(match?.group(1));
}
