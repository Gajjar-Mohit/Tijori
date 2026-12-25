import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';
import '../../../shared/widgets/bill_row.dart';

/// Stock screen matching Stitch "Stock — Shree Ganesh Kirana".
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _editProductDialog(Product? existing) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existing == null
          ? ''
          : (existing.sellingPricePaise / 100).toStringAsFixed(
              existing.sellingPricePaise % 100 == 0 ? 0 : 2,
            ),
    );
    final costCtrl = TextEditingController(
      text: existing?.costPricePaise == null
          ? ''
          : (existing!.costPricePaise! / 100).toStringAsFixed(
              existing.costPricePaise! % 100 == 0 ? 0 : 2,
            ),
    );
    final stockCtrl = TextEditingController(
      text: existing == null
          ? '0'
          : formatQuantity(
              existing.stockBaseQty,
              MeasureUnit.fromKey(existing.unitKey),
            ),
    );
    var unit = existing == null
        ? MeasureUnit.weight
        : MeasureUnit.fromKey(existing.unitKey);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Add product' : 'Edit ${existing.name}',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Product name'),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                DropdownButtonFormField<MeasureUnit>(
                  initialValue: unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: const [
                    DropdownMenuItem(
                      value: MeasureUnit.weight,
                      child: Text('Kilogram / gram (kg/g)'),
                    ),
                    DropdownMenuItem(
                      value: MeasureUnit.volume,
                      child: Text('Litre / mL (L/mL)'),
                    ),
                    DropdownMenuItem(
                      value: MeasureUnit.count,
                      child: Text('Piece (pc)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => unit = v);
                  },
                ),
                const SizedBox(height: TijoriSpacing.sm),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Selling price per ${unit.rateLabel} (₹)',
                  ),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                TextField(
                  controller: costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Cost price per ${unit.rateLabel} (₹, optional)',
                  ),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                TextField(
                  controller: stockCtrl,
                  decoration: InputDecoration(
                    labelText: 'Stock (${unit.rateLabel} / ${unit.baseLabel})',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final pricePaise = parseRupeesToPaise(priceCtrl.text);
                final costPaise = costCtrl.text.trim().isEmpty
                    ? null
                    : parseRupeesToPaise(costCtrl.text);
                final stockQty = parseQuantityToBase(stockCtrl.text, unit) ?? 0;
                if (nameCtrl.text.trim().isEmpty ||
                    pricePaise == null ||
                    pricePaise <= 0) {
                  return;
                }
                await ref
                    .read(shopRepositoryProvider)
                    .upsertProduct(
                      id: existing?.id,
                      name: nameCtrl.text,
                      unit: unit,
                      sellingPricePaise: pricePaise,
                      costPricePaise: costPaise,
                      stockBaseQty: stockQty,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    priceCtrl.dispose();
    costCtrl.dispose();
    stockCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsStreamProvider).value ?? const [];
    final shopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';

    final filtered = _query.isEmpty
        ? products
        : matchByName<Product>(
            query: _query,
            items: products,
            termsOf: (p) => [p.name, ...p.aliases.split(',')],
          );

    final lowStock = filtered
        .where((p) => p.stockBaseQty <= p.lowStockThresholdBaseQty)
        .toList();
    final normalStock = filtered
        .where((p) => p.stockBaseQty > p.lowStockThresholdBaseQty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/stock/new'),
              icon: const Icon(Icons.add_a_photo_outlined, size: 18),
              label: const Text('New stock'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Voice search (Demo)',
                  icon: const Icon(Icons.mic_rounded),
                  onPressed: () => context.push('/listening?mode=get_stock'),
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            if (lowStock.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: TijoriColors.danger,
                        size: 20,
                      ),
                      const SizedBox(width: TijoriSpacing.xs),
                      Text('Running low', style: TijoriText.titleMd(context)),
                    ],
                  ),
                  Text(
                    '${lowStock.length} items',
                    style: TijoriText.labelMd(context)
                        .copyWith(color: TijoriColors.danger),
                  ),
                ],
              ),
              const SizedBox(height: TijoriSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < lowStock.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: TijoriColors.hairline),
                      BillRow(
                        title: lowStock[i].name,
                        subtitle:
                            '${formatQuantity(lowStock[i].stockBaseQty, MeasureUnit.fromKey(lowStock[i].unitKey))} left',
                        amountText: '',
                        onTap: () => _editProductDialog(lowStock[i]),
                        trailing: OutlinedButton(
                          onPressed: () => BillReceiptHelper.shareOrderList(
                            shopName: shopName,
                            lowStockItems: [lowStock[i]],
                          ),
                          child: const Text('Order'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: TijoriSpacing.md),
            ],

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('All items', style: TijoriText.titleMd(context)),
                TextButton.icon(
                  onPressed: () => _editProductDialog(null),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add item'),
                ),
              ],
            ),
            const SizedBox(height: TijoriSpacing.xs),
            if (normalStock.isEmpty && lowStock.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.lg),
                  child: Text(
                    'No matching stock items.',
                    textAlign: TextAlign.center,
                    style: TijoriText.body(context)
                        .copyWith(color: TijoriColors.muted),
                  ),
                ),
              )
            else
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < normalStock.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: TijoriColors.hairline),
                      BillRow(
                        title: normalStock[i].name,
                        subtitle: formatRate(
                          normalStock[i].sellingPricePaise,
                          MeasureUnit.fromKey(normalStock[i].unitKey).rateLabel,
                        ),
                        amountText: formatQuantity(
                          normalStock[i].stockBaseQty,
                          MeasureUnit.fromKey(normalStock[i].unitKey),
                        ),
                        onTap: () => _editProductDialog(normalStock[i]),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: TijoriSpacing.md),
            if (lowStock.isNotEmpty)
              ElevatedButton.icon(
                onPressed: () => BillReceiptHelper.shareOrderList(
                  shopName: shopName,
                  lowStockItems: lowStock,
                ),
                icon: const Icon(Icons.list_alt_rounded),
                label: const Text('Create order list'),
              ),
          ],
        ),
      ),
    );
  }
}
