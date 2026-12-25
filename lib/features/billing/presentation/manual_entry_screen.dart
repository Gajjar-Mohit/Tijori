import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bill_row.dart';
import '../application/bill_draft_controller.dart';

/// Manual billing entry screen — doubles as Stitch's "No Internet · Manual entry" view.
class ManualEntryScreen extends ConsumerStatefulWidget {
  const ManualEntryScreen({super.key, this.showOfflineBanner = false});

  final bool showOfflineBanner;

  @override
  ConsumerState<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends ConsumerState<ManualEntryScreen> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1 kg');
  final _amountCtrl = TextEditingController();
  String? _formError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _addCustomItem(AppLocalizations l10n) {
    final name = _nameCtrl.text.trim();
    final qtyInput = _qtyCtrl.text.trim();
    final amountPaise = parseRupeesToPaise(_amountCtrl.text);

    if (name.isEmpty) {
      setState(() => _formError = l10n.enterItemNameError);
      return;
    }
    final lowerQty = qtyInput.toLowerCase();
    final defaultUnit = (lowerQty.contains('l') || lowerQty.contains('ml'))
        ? MeasureUnit.volume
        : (lowerQty.contains('pc') ? MeasureUnit.count : MeasureUnit.weight);
    final baseQty = parseQuantityToBase(qtyInput, defaultUnit);
    if (baseQty == null || baseQty <= 0) {
      setState(() => _formError = l10n.enterValidQtyError);
      return;
    }
    if (amountPaise == null || amountPaise <= 0) {
      setState(() => _formError = l10n.enterValidAmountError);
      return;
    }

    final ratePaise = defaultUnit == MeasureUnit.count
        ? roundHalfUpDiv(amountPaise, baseQty)
        : roundHalfUpDiv(amountPaise * defaultUnit.factor, baseQty);

    ref
        .read(billDraftControllerProvider.notifier)
        .addCustomLine(
          name: name,
          unit: defaultUnit,
          baseQuantity: baseQty,
          unitPricePaise: ratePaise,
        );
    setState(() {
      _formError = null;
      _nameCtrl.clear();
      _qtyCtrl.text = '1 kg';
      _amountCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = ref.watch(billDraftControllerProvider);
    final products = ref.watch(productsStreamProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.enterBillManually),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.total, style: TijoriText.labelSm(context)),
                Text(
                  formatInr(draft.totalPaise),
                  style: TijoriText.headlineSm(context)
                      .copyWith(fontFeatures: TijoriText.tabular),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.showOfflineBanner)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: TijoriSpacing.md,
                  vertical: TijoriSpacing.sm,
                ),
                decoration: const BoxDecoration(
                  color: TijoriColors.warningSurface,
                  border: Border(
                    bottom: BorderSide(color: TijoriColors.warningBorder),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 20,
                          color: TijoriColors.danger,
                        ),
                        const SizedBox(width: TijoriSpacing.sm),
                        Text(
                          l10n.noInternetManualEntry,
                          style: TijoriText.labelMd(context)
                              .copyWith(color: TijoriColors.primary),
                        ),
                      ],
                    ),
                    Text(l10n.offline, style: TijoriText.labelSm(context)),
                  ],
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                children: [
                  if (products.isNotEmpty) ...[
                    Text(
                      l10n.tapToAddFromStock,
                      style: TijoriText.labelMd(context),
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    Wrap(
                      spacing: TijoriSpacing.sm,
                      runSpacing: TijoriSpacing.sm,
                      children: [
                        for (final p in products)
                          ActionChip(
                            label: Text(
                              '${CatalogLocalizer.productName(l10n, p.name)} · ${formatRate(p.sellingPricePaise, MeasureUnit.fromKey(p.unitKey).rateLabel)}',
                              style: TijoriText.labelMd(context)
                                  .copyWith(color: TijoriColors.primary),
                            ),
                            backgroundColor: TijoriColors.surface,
                            side: const BorderSide(color: TijoriColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: TijoriRadius.mdAll,
                            ),
                            onPressed: () => ref
                                .read(billDraftControllerProvider.notifier)
                                .addProduct(p),
                          ),
                      ],
                    ),
                    const SizedBox(height: TijoriSpacing.md),
                  ],

                  if (draft.lines.isNotEmpty) ...[
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < draft.lines.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: TijoriColors.hairline,
                              ),
                            BillRow(
                              title: CatalogLocalizer.productName(
                                l10n,
                                draft.lines[i].name,
                              ),
                              subtitle: formatQuantityByRate(
                                baseQuantity: draft.lines[i].baseQuantity,
                                ratePaise: draft.lines[i].unitPricePaise,
                                unit: draft.lines[i].unit,
                              ),
                              amountText: formatInr(
                                draft.lines[i].lineTotalPaise,
                              ),
                              onTap: () => ref
                                  .read(billDraftControllerProvider.notifier)
                                  .removeLine(draft.lines[i].lineId),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: TijoriSpacing.md),
                  ],

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(TijoriSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.addNewItem,
                            style: TijoriText.titleMd(context),
                          ),
                          const SizedBox(height: TijoriSpacing.sm),
                          TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.itemNameHint,
                            ),
                          ),
                          const SizedBox(height: TijoriSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _qtyCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.quantityHint,
                                  ),
                                ),
                              ),
                              const SizedBox(width: TijoriSpacing.sm),
                              Expanded(
                                child: TextField(
                                  controller: _amountCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: InputDecoration(
                                    labelText: l10n.amountHint,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_formError != null) ...[
                            const SizedBox(height: TijoriSpacing.sm),
                            Text(
                              _formError!,
                              style: TijoriText.labelMd(context)
                                  .copyWith(color: TijoriColors.danger),
                            ),
                          ],
                          const SizedBox(height: TijoriSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () => _addCustomItem(l10n),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.addItem),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(TijoriSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: draft.lines.isEmpty
                      ? null
                      : () => context.push('/confirm'),
                  child: Text(l10n.continueLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
