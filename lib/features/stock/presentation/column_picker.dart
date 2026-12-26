import 'package:material_ui/material_ui.dart';

import '../../../core/stock/table_import.dart';

/// Asks which column is which when a spreadsheet has unfamiliar headings.
Future<ColumnMapping?> pickColumns(
  BuildContext context,
  List<List<String>> rows,
) {
  final width = rows.fold(0, (w, r) => r.length > w ? r.length : w);
  var name = 0;
  int? quantity = width > 1 ? 1 : null;
  int? unit;
  int? rate;
  int? amount;
  var hasHeader = true;

  return showDialog<ColumnMapping>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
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
                      '${i + 1}: ${i < rows.first.length ? rows.first[i] : ''}',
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
                field('Item name', name, (v) => name = v ?? 0),
                field('Quantity', quantity, (v) => quantity = v),
                field('Unit', unit, (v) => unit = v),
                field('Rate', rate, (v) => rate = v),
                field('Amount', amount, (v) => amount = v),
                SwitchListTile(
                  title: const Text('First row is a heading'),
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
                  headerRow: hasHeader ? 0 : -1,
                  name: name,
                  quantity: quantity,
                  unit: unit,
                  rate: rate,
                  amount: amount,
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
