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
    this.sellingPricePaise,
    this.rawText,
    this.confidence,
    this.hint,
  });

  final String name;
  final double? quantity;
  final String? unit;
  final int? ratePaise;
  final int? amountPaise;

  /// Optional selling price / MRP imported from a spreadsheet column.
  final int? sellingPricePaise;

  /// Original line text as seen on the paper, if provided by the reader.
  final String? rawText;

  /// Reader confidence from 0.0 to 1.0, when available.
  final double? confidence;

  /// Context note carried over when a compound line is split into two rows.
  final String? hint;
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
    final items = _unwrapValue(result['items']);
    if (items is List) {
      for (final item in items) {
        if (item is! Map) continue;
        final nameField = item['name'];
        final name = cleanText(_unwrapValue(nameField));
        if (name == null) continue;
        final qtyRaw = _unwrapValue(item['quantity']);
        var quantity = parseNumber(qtyRaw);
        var unit = cleanText(_unwrapValue(item['unit']));
        // "5kg" typed into the quantity field still carries its unit.
        unit ??= unitSuffix(qtyRaw);
        if (quantity != null && quantity <= 0) quantity = null;
        final confidence =
            _parseConfidence(item['confidence']) ??
            _parseConfidence(nameField is Map ? nameField['confidence'] : null);
        lines.add(
          ScannedLine(
            name: name,
            quantity: quantity,
            unit: unit,
            ratePaise: parsePaise(_unwrapValue(item['rate'])),
            amountPaise: parsePaise(_unwrapValue(item['amount'])),
            rawText: cleanText(_unwrapValue(item['raw_text'])),
            confidence: confidence,
          ),
        );
      }
    }
    return ScannedDocument(
      supplierName: cleanText(_unwrapValue(result['supplier_name'])),
      billRef: cleanText(_unwrapValue(result['bill_number'])),
      totalPaise: parsePaise(_unwrapValue(result['bill_total'])),
      lines: lines,
    );
  }
}

Object? _unwrapValue(Object? field) {
  if (field is Map && field.containsKey('value')) {
    return field['value'];
  }
  return field;
}

double? _parseConfidence(Object? value) {
  if (value is num && value.isFinite && value >= 0 && value <= 1) {
    return value.toDouble();
  }
  return null;
}

/// Splits a line that names two items joined by a conjunction (e.g.
/// "पोहा और रवा", "देसी घी और Amul Butter", "Poha and Rava").
/// Returns the original single-element list when the name does not look
/// compound.
List<String> splitCompoundName(String name) {
  final parts = name
      .split(
        RegExp(
          r'\s+(?:and|aur|ane|और|एवं|तथा|અને|आणि|এবং|மற்றும்|మరియు|ಮತ್ತು|ഒപ്പം|ਤੇ|&|\+)\s+|\s*[&+]\s*',
          caseSensitive: false,
          unicode: true,
        ),
      )
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  return parts.length >= 2 ? parts : [name.trim()];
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
