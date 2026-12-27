import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import 'intake_row.dart';

/// Lets the shopkeeper correct one row. Changes apply only on "Confirm".
class IntakeRowEditor extends StatefulWidget {
  const IntakeRowEditor({
    super.key,
    required this.row,
    required this.catalog,
    this.onSplit,
  });

  final IntakeRow row;
  final List<Product> catalog;
  final VoidCallback? onSplit;

  @override
  State<IntakeRowEditor> createState() => _IntakeRowEditorState();
}

class _IntakeRowEditorState extends State<IntakeRowEditor> {
  late Product? _product = widget.row.product;
  late MeasureUnit _unit = widget.row.unit;
  late final _name = TextEditingController(text: widget.row.name);
  late final _qty = TextEditingController(
    text: widget.row.baseQuantity == null
        ? ''
        : formatQuantity(widget.row.baseQuantity!, widget.row.unit),
  );
  late final _cost = TextEditingController(
    text: _rupees(widget.row.unitCostPaise),
  );
  late final _sell = TextEditingController(
    text: _rupees(widget.row.sellingPricePaise),
  );
  String? _error;

  static String _rupees(int? paise) =>
      paise == null ? '' : (paise / 100).toStringAsFixed(2);

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _cost.dispose();
    _sell.dispose();
    super.dispose();
  }

  void _choose(Product? product) {
    final preview = IntakeRow(line: widget.row.line, unit: _unit)
      ..name = widget.row.name
      ..assign(product);
    setState(() {
      _product = product;
      _unit = preview.unit;
      _qty.text = preview.baseQuantity == null
          ? ''
          : formatQuantity(preview.baseQuantity!, preview.unit);
      _cost.text = _rupees(preview.unitCostPaise);
    });
  }

  void _confirm() {
    final editedName = _name.text.trim();
    final quantity = parseQuantityToBase(_qty.text, _unit);
    final cost = parseRupeesToPaise(_cost.text);
    final sell = parseRupeesToPaise(_sell.text);
    if (_product == null && editedName.isEmpty) {
      setState(() => _error = 'Enter a name for the new item');
      return;
    }
    if (quantity == null) {
      setState(() => _error = 'Enter a quantity, for example 5 kg or 500 g');
      return;
    }
    if (_cost.text.trim().isNotEmpty && (cost == null || cost <= 0)) {
      setState(() => _error = 'Enter a valid cost, or leave it empty');
      return;
    }
    if (_product == null &&
        _sell.text.trim().isNotEmpty &&
        (sell == null || sell <= 0)) {
      setState(() => _error = 'Enter a valid selling price, or leave it empty');
      return;
    }
    widget.row
      ..name = _product == null ? editedName : widget.row.name
      ..product = _product
      ..unit = _unit
      ..baseQuantity = quantity
      ..unitCostPaise = _cost.text.trim().isEmpty ? null : cost
      ..sellingPricePaise = _product == null && _sell.text.trim().isNotEmpty
          ? sell
          : null
      ..fromLastPrice = false
      ..assumedUnit = false
      ..confirmed = true
      ..skipped = false;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hint = widget.row.line.hint ?? widget.row.line.rawText;
    return Padding(
      padding: EdgeInsets.only(
        left: TijoriSpacing.md,
        right: TijoriSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + TijoriSpacing.md,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              CatalogLocalizer.productName(l10n, widget.row.name),
              style: TijoriText.titleMd(context),
            ),
            if (hint != null && hint != widget.row.name) ...[
              const SizedBox(height: TijoriSpacing.xs),
              Text(hint, style: TijoriText.labelSm(context)),
            ],
            if (widget.row.looksCompound && widget.onSplit != null) ...[
              const SizedBox(height: TijoriSpacing.sm),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onSplit!();
                },
                icon: const Icon(Icons.call_split_rounded),
                label: const Text('Split into separate items'),
              ),
            ],
            const SizedBox(height: TijoriSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _product?.id ?? '',
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Product'),
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('+ Add as new product'),
                ),
                for (final p in widget.catalog)
                  DropdownMenuItem(
                    value: p.id,
                    child: Text(CatalogLocalizer.productName(l10n, p.name)),
                  ),
              ],
              onChanged: (id) =>
                  _choose(widget.catalog.where((p) => p.id == id).firstOrNull),
            ),
            if (_product == null) ...[
              const SizedBox(height: TijoriSpacing.sm),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  helperText: 'Fix OCR text before saving as a new item',
                ),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              SegmentedButton<MeasureUnit>(
                segments: [
                  for (final u in MeasureUnit.values)
                    ButtonSegment(value: u, label: Text(u.rateLabel)),
                ],
                selected: {_unit},
                onSelectionChanged: (s) => setState(() => _unit = s.first),
              ),
            ],
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: _qty,
              decoration: InputDecoration(
                labelText: 'Quantity (${_unit.rateLabel})',
              ),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Cost ₹ per ${_unit.rateLabel}',
                helperText: 'Leave empty if not known',
              ),
            ),
            if (_product == null) ...[
              const SizedBox(height: TijoriSpacing.sm),
              TextField(
                controller: _sell,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText:
                      'Selling price ₹ per ${_unit.rateLabel} (optional)',
                  helperText: 'Leave empty to set it later while billing',
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: TijoriSpacing.sm),
              Text(
                _error!,
                style: TijoriText.labelMd(context)
                    .copyWith(color: TijoriColors.danger),
              ),
            ],
            const SizedBox(height: TijoriSpacing.md),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    widget.row.skipped = true;
                    Navigator.pop(context);
                  },
                  child: const Text('Skip item'),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _confirm,
                  child: const Text('Confirm'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
