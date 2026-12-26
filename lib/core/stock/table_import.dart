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
  });

  /// Index of the header row, or -1 when the file has none.
  final int headerRow;
  final int name;
  final int? quantity;
  final int? unit;
  final int? rate;
  final int? amount;
}

List<List<String>> parseCsv(List<int> bytes) {
  var text = utf8.decode(bytes, allowMalformed: true);
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  final firstLine = text.split('\n').first;
  var delimiter = ',';
  for (final d in ['\t', ';']) {
    if (d.allMatches(firstLine).length > delimiter.allMatches(firstLine).length) {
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
  'name': ['item', 'name', 'product', 'particular', 'description', 'goods', 'सामान', 'वस्तु', 'आइटम', 'વસ્તુ', 'આઇટમ', 'વિગત'],
  'quantity': ['qty', 'quantity', 'मात्रा', 'नग', 'જથ્થો', 'નંગ'],
  'unit': ['unit', 'uom', 'इकाई', 'એકમ'],
  'rate': ['rate', 'price', 'cost', 'भाव', 'दर', 'ભાવ', 'દર'],
  'amount': ['amount', 'total', 'value', 'रकम', 'राशि', 'રકમ'],
};

/// Finds the header row and columns, or null if the user has to choose.
ColumnMapping? guessMapping(List<List<String>> rows) {
  for (var r = 0; r < rows.length && r < 15; r++) {
    final found = <String, int>{};
    for (var c = 0; c < rows[r].length; c++) {
      final header = rows[r][c].toLowerCase();
      if (header.isEmpty) continue;
      for (final entry in _headerWords.entries) {
        if (!found.containsKey(entry.key) &&
            entry.value.any(header.contains)) {
          found[entry.key] = c;
          break;
        }
      }
    }
    if (found.containsKey('name') && found.length >= 2) {
      return ColumnMapping(
        headerRow: r,
        name: found['name']!,
        quantity: found['quantity'],
        unit: found['unit'],
        rate: found['rate'],
        amount: found['amount'],
      );
    }
  }
  return null;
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
        unit: cleanText(cell(rows[r], mapping.unit)) ?? unitSuffix(quantityText),
        ratePaise: parsePaise(cell(rows[r], mapping.rate)),
        amountPaise: parsePaise(cell(rows[r], mapping.amount)),
      ),
    );
  }
  if (lines.length > kMaxImportRows) {
    throw const TableImportException('Too many rows (limit 500).');
  }
  return ScannedDocument(lines: lines);
}
