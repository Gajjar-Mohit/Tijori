import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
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

  Future<void> _editProductDialog(
    AppLocalizations l10n,
    Product? existing,
  ) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existing == null || existing.sellingPricePaise <= 0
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
            existing == null
                ? l10n.addProduct
                : l10n.editItemTitle(
                    CatalogLocalizer.productName(l10n, existing.name),
                  ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: l10n.productName),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                DropdownButtonFormField<MeasureUnit>(
                  initialValue: unit,
                  decoration: InputDecoration(labelText: l10n.unit),
                  items: [
                    DropdownMenuItem(
                      value: MeasureUnit.weight,
                      child: Text(l10n.unitWeightLabel),
                    ),
                    DropdownMenuItem(
                      value: MeasureUnit.volume,
                      child: Text(l10n.unitVolumeLabel),
                    ),
                    DropdownMenuItem(
                      value: MeasureUnit.count,
                      child: Text(l10n.unitCountLabel),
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
                    labelText: l10n.sellingPricePerUnit(unit.rateLabel),
                    helperText: 'Optional — leave empty to set while billing',
                  ),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                TextField(
                  controller: costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.costPricePerUnit(unit.rateLabel),
                  ),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                TextField(
                  controller: stockCtrl,
                  decoration: InputDecoration(
                    labelText:
                        '${l10n.navStock} (${unit.rateLabel} / ${unit.baseLabel})',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: TijoriColors.danger,
                ),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: ctx,
                    builder: (dctx) => AlertDialog(
                      title: Text(
                        '${l10n.delete} ${CatalogLocalizer.productName(l10n, existing.name)}?',
                      ),
                      content: const Text(
                        'This item will be archived and removed from stock lists.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dctx, false),
                          child: Text(l10n.cancel),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: TijoriColors.danger,
                          ),
                          onPressed: () => Navigator.pop(dctx, true),
                          child: Text(l10n.delete),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await ref
                        .read(shopRepositoryProvider)
                        .softDeleteProduct(existing.id);
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                child: Text(l10n.delete),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final priceText = priceCtrl.text.trim();
                final pricePaise = priceText.isEmpty
                    ? 0
                    : parseRupeesToPaise(priceText);
                final costPaise = costCtrl.text.trim().isEmpty
                    ? null
                    : parseRupeesToPaise(costCtrl.text);
                final stockQty = parseQuantityToBase(stockCtrl.text, unit) ?? 0;
                if (nameCtrl.text.trim().isEmpty ||
                    pricePaise == null ||
                    pricePaise < 0) {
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
              child: Text(l10n.save),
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
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(productsStreamProvider).value ?? const [];
    final rawShopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';
    final shopName = CatalogLocalizer.shopName(l10n, rawShopName);

    final filtered = _query.isEmpty
        ? products
        : matchByName<Product>(
            query: _query,
            items: products,
            termsOf: (p) => [
              p.name,
              CatalogLocalizer.productName(l10n, p.name),
              ...p.aliases.split(','),
            ],
          );

    final lowStock = filtered
        .where((p) => p.stockBaseQty <= p.lowStockThresholdBaseQty)
        .toList();
    final normalStock = filtered
        .where((p) => p.stockBaseQty > p.lowStockThresholdBaseQty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navStock),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/stock/new'),
              icon: const Icon(Icons.add_a_photo_outlined, size: 18),
              label: Text(l10n.newStock),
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
                hintText: l10n.searchItemsHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: l10n.simulatedVoiceInput,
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
                      Text(l10n.runningLow, style: TijoriText.titleMd(context)),
                    ],
                  ),
                  Text(
                    l10n.itemCount(lowStock.length),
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
                        title: CatalogLocalizer.productName(
                          l10n,
                          lowStock[i].name,
                        ),
                        subtitle: l10n.leftQty(
                          formatQuantity(
                            lowStock[i].stockBaseQty,
                            MeasureUnit.fromKey(lowStock[i].unitKey),
                          ),
                        ),
                        amountText: '',
                        onTap: () => _editProductDialog(l10n, lowStock[i]),
                        trailing: OutlinedButton(
                          onPressed: () => BillReceiptHelper.shareOrderList(
                            shopName: shopName,
                            lowStockItems: [lowStock[i]],
                          ),
                          child: Text(l10n.order),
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
                Text(l10n.allItems, style: TijoriText.titleMd(context)),
                TextButton.icon(
                  onPressed: () => _editProductDialog(l10n, null),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.addItem),
                ),
              ],
            ),
            const SizedBox(height: TijoriSpacing.xs),
            if (normalStock.isEmpty && lowStock.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.lg),
                  child: Text(
                    l10n.noMatchingStock,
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
                        title: CatalogLocalizer.productName(
                          l10n,
                          normalStock[i].name,
                        ),
                        subtitle: normalStock[i].sellingPricePaise > 0
                            ? formatRate(
                                normalStock[i].sellingPricePaise,
                                MeasureUnit.fromKey(normalStock[i].unitKey)
                                    .rateLabel,
                              )
                            : 'Price pending',
                        amountText: formatQuantity(
                          normalStock[i].stockBaseQty,
                          MeasureUnit.fromKey(normalStock[i].unitKey),
                        ),
                        onTap: () => _editProductDialog(l10n, normalStock[i]),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: TijoriSpacing.md),
            if (lowStock.isNotEmpty)
              ElevatedButton.icon(
                onPressed: () => context.push('/stock/orders'),
                icon: const Icon(Icons.list_alt_rounded),
                label: Text(l10n.createOrderList),
              ),
          ],
        ),
      ),
    );
  }
}
