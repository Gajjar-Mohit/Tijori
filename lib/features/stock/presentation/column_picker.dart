import 'package:material_ui/material_ui.dart';

import '../../../core/stock/table_import.dart';

/// Asks which column is which only when automatic detection cannot tell.
/// Automatically skips leading title/banner rows when previewing labels.
Future<ColumnMapping?> pickColumns(
  BuildContext context,
  List<List<String>> rows,
) {
  final width = rows.fold(0, (w, r) => r.length > w ? r.length : w);
  // Skip single-cell title banners such as "KIRANA STORE OPENING STOCK".
  var headerIndex = 0;
  for (var r = 0; r < rows.length && r < 10; r++) {
    final filled = rows[r].where((c) => c.trim().isNotEmpty).length;
    if (filled >= 2) {
      headerIndex = r;
      break;
    }
  }
  final preview = rows[headerIndex];
  var name = 0;
  int? quantity = width > 1 ? 1 : null;
  int? unit;
  int? rate;
  int? amount;
  int? sellingPrice;
  var hasHeader = true;

  return showDialog<ColumnMapping>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final activeRow = hasHeader
            ? rows[headerIndex]
            : (headerIndex + 1 < rows.length ? rows[headerIndex + 1] : preview);
        Widget field(String label, int? value, ValueChanged<int?> onChanged) =>
            DropdownButtonFormField<int>(
              initialValue: value ?? -1,
              isExpanded: true,
              decoration: InputDecoration(labelText: label),
              items: [
                const DropdownMenuItem(value: -1, child: Text('—')),
                for (var i = 0; i < width; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      '${i + 1}: ${i < activeRow.length ? activeRow[i] : ''}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) =>
                  setState(() => onChanged(v == null || v < 0 ? null : v)),
            );

        return AlertDialog(
          title: const Text('Choose columns'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (headerIndex > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Skipped $headerIndex title row${headerIndex == 1 ? '' : 's'} above the table.',
                    ),
                  ),
                field('Item name', name, (v) => name = v ?? 0),
                field('Quantity', quantity, (v) => quantity = v),
                field('Unit', unit, (v) => unit = v),
                field('Cost / Rate', rate, (v) => rate = v),
                field('Amount', amount, (v) => amount = v),
                field(
                  'Selling price (optional)',
                  sellingPrice,
                  (v) => sellingPrice = v,
                ),
                SwitchListTile(
                  title: const Text('Table starts with a heading'),
                  value: hasHeader,
                  onChanged: (v) => setState(() => hasHeader = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(
                context,
                ColumnMapping(
                  headerRow: hasHeader ? headerIndex : headerIndex - 1,
                  name: name,
                  quantity: quantity,
                  unit: unit,
                  rate: rate,
                  amount: amount,
                  sellingPrice: sellingPrice,
                ),
              ),
              child: const Text('Use these'),
            ),
          ],
        );
      },
    ),
  );
}
