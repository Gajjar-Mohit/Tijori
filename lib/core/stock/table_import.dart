/// Reads stock rows from CSV and Excel (.xlsx) files on the device. Sarvam
/// does not accept spreadsheets, and parsing them locally is exact and free.
library;

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import 'scanned_document.dart';

const int kMaxImportRows = 500;
const int kMaxSheetBytes = 20 * 1024 * 1024;

class TableImportException implements Exception {
  const TableImportException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Which column holds what. Only [name] is mandatory.
class ColumnMapping {
  const ColumnMapping({
    required this.headerRow,
    required this.name,
    this.quantity,
    this.unit,
    this.rate,
    this.amount,
    this.sellingPrice,
  });

  /// Index of the header row, or -1 when the file has none.
  final int headerRow;
  final int name;
  final int? quantity;
  final int? unit;
  final int? rate;
  final int? amount;
  final int? sellingPrice;
}

List<List<String>> parseCsv(List<int> bytes) {
  var text = utf8.decode(bytes, allowMalformed: true);
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  final firstLine = text.split('\n').first;
  var delimiter = ',';
  for (final d in ['\t', ';']) {
    if (d.allMatches(firstLine).length >
        delimiter.allMatches(firstLine).length) {
      delimiter = d;
    }
  }

  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  void endRow() {
    row.add(cell.toString().trim());
    cell.clear();
    if (row.any((c) => c.isNotEmpty)) rows.add(row);
    row = <String>[];
    if (rows.length > kMaxImportRows + 20) {
      throw const TableImportException('Too many rows (limit 500).');
    }
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c != '"') {
        cell.write(c);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (c == '"' && cell.isEmpty) {
      quoted = true;
    } else if (c == delimiter) {
      row.add(cell.toString().trim());
      cell.clear();
    } else if (c == '\n') {
      endRow();
    } else if (c != '\r') {
      cell.write(c);
    }
  }
  endRow();
  return rows;
}

/// Reads the first worksheet of an .xlsx workbook.
List<List<String>> parseXlsx(List<int> bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    String? read(String path) {
      final file = archive.findFile(path);
      if (file == null) return null;
      if (file.size > kMaxSheetBytes) {
        throw const TableImportException('This spreadsheet is too large.');
      }
      return utf8.decode(file.content as List<int>, allowMalformed: true);
    }

    final shared = <String>[];
    final sharedXml = read('xl/sharedStrings.xml');
    if (sharedXml != null) {
      for (final si in XmlDocument.parse(sharedXml).findAllElements('si')) {
        shared.add(si.findAllElements('t').map((t) => t.innerText).join());
      }
    }

    final sheetPaths =
        archive.files
            .map((f) => f.name)
            .where((n) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(n))
            .toList()
          ..sort(
            (a, b) => a.length != b.length
                ? a.length.compareTo(b.length)
                : a.compareTo(b),
          );
    if (sheetPaths.isEmpty) {
      throw const TableImportException('No worksheet found in this file.');
    }

    final rows = <List<String>>[];
    final sheet = XmlDocument.parse(read(sheetPaths.first)!);
    for (final rowElement in sheet.findAllElements('row')) {
      final cells = <int, String>{};
      var next = 0;
      for (final c in rowElement.findElements('c')) {
        final column = _columnIndex(c.getAttribute('r')) ?? next;
        next = column + 1;
        if (column > 50) continue;
        final type = c.getAttribute('t');
        var value = c.getElement('v')?.innerText ?? '';
        if (type == 's') {
          final index = int.tryParse(value);
          value = index != null && index >= 0 && index < shared.length
              ? shared[index]
              : '';
        } else if (type == 'inlineStr') {
          value = c.findAllElements('t').map((t) => t.innerText).join();
        }
        cells[column] = value.trim();
      }
      if (cells.values.every((v) => v.isEmpty)) continue;
      final width = cells.keys.reduce((a, b) => a > b ? a : b) + 1;
      rows.add([for (var i = 0; i < width; i++) cells[i] ?? '']);
      if (rows.length > kMaxImportRows + 20) {
        throw const TableImportException('Too many rows (limit 500).');
      }
    }
    return rows;
  } on TableImportException {
    rethrow;
  } catch (_) {
    throw const TableImportException(
      'Could not open this Excel file. Save it as .xlsx or CSV and try again.',
    );
  }
}

int? _columnIndex(String? reference) {
  if (reference == null) return null;
  var index = 0;
  for (final unit in reference.codeUnits) {
    if (unit < 65 || unit > 90) break;
    index = index * 26 + unit - 64;
  }
  return index == 0 ? null : index - 1;
}

const _headerWords = {
  'name': [
    'item',
    'name',
    'product',
    'particular',
    'description',
    'desc',
    'goods',
    'material',
    'sku',
    'commodity',
    'सामान',
    'वस्तु',
    'आइटम',
    'नाम',
    'વસ્તુ',
    'આઇટમ',
    'વિગત',
    'નામ',
  ],
  'quantity': [
    'qty',
    'quantity',
    'opening stock',
    'closing stock',
    'current stock',
    'stock',
    'opening',
    'balance',
    'count',
    'weight',
    'मात्रा',
    'नग',
    'स्टॉक',
    'જથ્થો',
    'નંગ',
    'સ્ટોક',
  ],
  'unit': ['unit', 'uom', 'pack', 'measure', 'इकाई', 'એકમ', 'યુનિટ'],
  'sellingPrice': [
    'selling price',
    'sale price',
    'sell price',
    'selling rate',
    'mrp',
    'sp',
    'retail price',
    'बिक्री भाव',
    'विक्रय मूल्य',
    'વેચાણ ભાવ',
  ],
  'rate': [
    'purchase rate',
    'purchase price',
    'cost price',
    'buy price',
    'unit cost',
    'unit price',
    'rate',
    'price',
    'cost',
    'cp',
    'भाव',
    'दर',
    'खरीद भाव',
    'ભાવ',
    'દર',
    'ખરીદ ભાવ',
  ],
  'amount': [
    'line total',
    'net amount',
    'taxable value',
    'amount',
    'total',
    'value',
    'amt',
    'रकम',
    'राशि',
    'कुल',
    'રકમ',
    'કુલ',
  ],
};

final RegExp _unitTokenPattern = RegExp(
  r'^(kg|kgs|kilo|g|gm|gms|gram|grams|l|lt|ltr|litre|liter|ml|pc|pcs|piece|pieces|nos|no|box|bag|dozen|doz|pack|pkt|dabba|can|bottle|btl|qtl|quintal|किलो|ग्राम|लीटर|नग|दर्जन|કિલો|ગ્રામ|લિટર|નંગ|ડઝન)$',
  caseSensitive: false,
  unicode: true,
);

/// Finds the best header row across the top 15 rows (skipping title banners
/// like "KIRANA STORE OPENING STOCK"), or infers columns directly from cell
/// contents when headers are missing or unfamiliar. Zero LLM tokens.
ColumnMapping? guessMapping(List<List<String>> rows) {
  ColumnMapping? best;
  var bestScore = 0;

  for (var r = 0; r < rows.length && r < 15; r++) {
    final row = rows[r];
    final nonEmpty = row.where((c) => c.trim().isNotEmpty).length;
    if (nonEmpty < 2) continue;

    final found = <String, int>{};
    for (var c = 0; c < row.length; c++) {
      final header = row[c].toLowerCase().trim();
      if (header.isEmpty) continue;
      // Avoid mistaking a long title banner cell for a column heading.
      if (header.length > 42) continue;
      // Check `sellingPrice` before `rate` so "Selling Price" doesn't collide
      // with "price".
      for (final key in const [
        'sellingPrice',
        'name',
        'quantity',
        'unit',
        'rate',
        'amount',
      ]) {
        if (found.containsKey(key)) continue;
        final words = _headerWords[key]!;
        if (words.any(header.contains)) {
          found[key] = c;
          break;
        }
      }
    }

    if (found.containsKey('name') && found.length >= 2) {
      // Strongly prefer rows with more matched headers and actual data below.
      final score = found.length * 10 + (r + 1 < rows.length ? 3 : 0);
      if (score > bestScore) {
        bestScore = score;
        best = ColumnMapping(
          headerRow: r,
          name: found['name']!,
          quantity: found['quantity'],
          unit: found['unit'],
          rate: found['rate'],
          amount: found['amount'],
          sellingPrice: found['sellingPrice'],
        );
      }
    }
  }
  if (best != null) return best;

  return inferMappingFromContent(rows);
}

/// Infers column roles directly from cell data when headers are absent or
/// non-standard. Skips leading banner rows automatically.
ColumnMapping? inferMappingFromContent(List<List<String>> rows) {
  if (rows.length < 2) return null;
  final width = rows.fold(0, (w, r) => r.length > w ? r.length : w);
  if (width < 2) return null;

  // Find first row that looks like tabular data (at least 2 non-empty cells).
  var startRow = 0;
  for (var r = 0; r < rows.length && r < 10; r++) {
    final filled = rows[r].where((c) => c.trim().isNotEmpty).length;
    if (filled >= 2) {
      startRow = r;
      break;
    }
  }
  // If `startRow` itself has mostly text while following rows have numbers,
  // treat `startRow` as the header row.
  bool rowHasNumeric(List<String> row) => row.any(
    (c) => parseNumber(c) != null && !RegExp(r'^[a-zA-Z]').hasMatch(c.trim()),
  );
  final hasHeader =
      startRow + 1 < rows.length &&
      !rowHasNumeric(rows[startRow]) &&
      rowHasNumeric(rows[startRow + 1]);
  final dataStart = hasHeader ? startRow + 1 : startRow;
  final sampleEnd = rows.length < dataStart + 30 ? rows.length : dataStart + 30;
  if (dataStart >= sampleEnd) return null;

  final nameScores = List<double>.filled(width, 0);
  final unitScores = List<double>.filled(width, 0);
  final numCols = <int, List<double>>{};

  for (var c = 0; c < width; c++) {
    var total = 0;
    var textLike = 0;
    var unitLike = 0;
    var serialLike = 0;
    final nums = <double>[];
    for (var r = dataStart; r < sampleEnd; r++) {
      final raw = c < rows[r].length ? rows[r][c].trim() : '';
      if (raw.isEmpty) continue;
      total++;
      if (_unitTokenPattern.hasMatch(raw)) {
        unitLike++;
        continue;
      }
      final n = parseNumber(raw);
      final isPureNumber =
          n != null &&
          RegExp(
            r'^[₹\s,.\d/-]+(?:\s*(?:kg|kgs|g|gm|gms|l|lt|ltr|ml|pc|pcs|nos))?$',
            caseSensitive: false,
          ).hasMatch(asciiDigits(raw));
      if (isPureNumber) {
        nums.add(n);
        if (n == (r - dataStart + 1).toDouble()) serialLike++;
      } else if (RegExp(r'[\p{L}]', unicode: true).hasMatch(raw)) {
        textLike++;
      }
    }
    if (total == 0) continue;
    unitScores[c] = unitLike / total;
    nameScores[c] = textLike / total;
    // Ignore serial-number columns (1, 2, 3, ...).
    if (nums.length / total >= 0.5 && serialLike < nums.length * 0.85) {
      numCols[c] = nums;
    }
  }

  // Pick the strongest text column as item name.
  int? nameCol;
  var bestName = 0.5;
  for (var c = 0; c < width; c++) {
    if (unitScores[c] >= 0.5) continue;
    if (nameScores[c] > bestName) {
      bestName = nameScores[c];
      nameCol = c;
    }
  }
  if (nameCol == null || numCols.isEmpty) return null;

  int? unitCol;
  for (var c = 0; c < width; c++) {
    if (unitScores[c] >= 0.5) {
      unitCol = c;
      break;
    }
  }

  final numericIndices = numCols.keys.toList()..sort();
  int? qtyCol;
  int? rateCol;
  int? amountCol;

  // Check if any triple satisfies qty × rate ≈ amount across sample rows.
  if (numericIndices.length >= 3) {
    outer:
    for (final q in numericIndices) {
      for (final rt in numericIndices) {
        if (rt == q) continue;
        for (final am in numericIndices) {
          if (am == q || am == rt) continue;
          var matched = 0;
          var checked = 0;
          for (var r = dataStart; r < sampleEnd; r++) {
            final qv = q < rows[r].length ? parseNumber(rows[r][q]) : null;
            final rv = rt < rows[r].length ? parseNumber(rows[r][rt]) : null;
            final av = am < rows[r].length ? parseNumber(rows[r][am]) : null;
            if (qv == null || rv == null || av == null || av <= 0) continue;
            checked++;
            if ((qv * rv - av).abs() <= av * 0.05) matched++;
          }
          if (checked >= 2 && matched / checked >= 0.7) {
            qtyCol = q;
            rateCol = rt;
            amountCol = am;
            break outer;
          }
        }
      }
    }
  }

  if (qtyCol == null) {
    // Prefer a numeric column right after name/unit as quantity.
    qtyCol = numericIndices.firstWhere(
      (c) => c > nameCol!,
      orElse: () => numericIndices.first,
    );
    final rest = numericIndices.where((c) => c != qtyCol).toList();
    if (rest.length == 1) {
      rateCol = rest.first;
    } else if (rest.length >= 2) {
      rateCol = rest.first;
      amountCol = rest.last;
    }
  }

  return ColumnMapping(
    headerRow: hasHeader ? startRow : -1,
    name: nameCol,
    quantity: qtyCol,
    unit: unitCol,
    rate: rateCol,
    amount: amountCol,
  );
}

ScannedDocument documentFromTable(
  List<List<String>> rows,
  ColumnMapping mapping,
) {
  final lines = <ScannedLine>[];
  String cell(List<String> row, int? index) =>
      index == null || index >= row.length ? '' : row[index];
  for (var r = mapping.headerRow + 1; r < rows.length; r++) {
    final name = cleanText(cell(rows[r], mapping.name));
    if (name == null) continue;
    final lower = name.toLowerCase();
    if (lower == 'total' || lower == 'grand total' || lower == 'subtotal') {
      continue;
    }
    final quantityText = cell(rows[r], mapping.quantity);
    final quantity = parseNumber(quantityText);
    lines.add(
      ScannedLine(
        name: name,
        quantity: quantity == null || quantity <= 0 ? null : quantity,
        unit:
            cleanText(cell(rows[r], mapping.unit)) ?? unitSuffix(quantityText),
        ratePaise: parsePaise(cell(rows[r], mapping.rate)),
        amountPaise: parsePaise(cell(rows[r], mapping.amount)),
        sellingPricePaise: parsePaise(cell(rows[r], mapping.sellingPrice)),
      ),
    );
  }
  if (lines.length > kMaxImportRows) {
    throw const TableImportException('Too many rows (limit 500).');
  }
  return ScannedDocument(lines: lines);
}
