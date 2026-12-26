import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../l10n/app_localizations.dart';

/// `[01.2.1 Bill]` Edit & Delete Bill screen with quantity steppers, payment
/// mode switching, add/remove items, and audit-safe save/delete.
class EditBillScreen extends ConsumerStatefulWidget {
  const EditBillScreen({super.key, required this.billId});

  final String billId;

  @override
  ConsumerState<EditBillScreen> createState() => _EditBillScreenState();
}

class _EditableBillLine {
  _EditableBillLine({
    this.productId,
    required this.name,
    required this.unit,
    required this.baseQuantity,
    required this.unitPricePaise,
    this.costPricePaise,
  });

  final String? productId;
  final String name;
  final MeasureUnit unit;
  int baseQuantity;
  int unitPricePaise;
  final int? costPricePaise;

  int get stepBase => unit == MeasureUnit.count ? 1 : 500;
  int get lineTotalPaise => calculateLinePaise(
    baseQuantity: baseQuantity,
    ratePaise: unitPricePaise,
    unit: unit,
  );
}

class _EditBillScreenState extends ConsumerState<EditBillScreen> {
  Bill? _bill;
  String _paymentMode = 'cash';
  String? _customerId;
  final List<_EditableBillLine> _lines = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBill();
  }

  Future<void> _loadBill() async {
    final result = await ref
        .read(shopRepositoryProvider)
        .getBillWithItems(widget.billId);
    if (!mounted) return;
    if (result == null) {
      setState(() {
        _loading = false;
        _error = 'Bill not found';
      });
      return;
    }
    setState(() {
      _bill = result.bill;
      _paymentMode = result.bill.paymentMode;
      _customerId = result.bill.customerId;
      _lines
        ..clear()
        ..addAll(
          result.items.map(
            (i) => _EditableBillLine(
              productId: i.productId,
              name: i.productNameSnapshot,
              unit: MeasureUnit.fromKey(i.unitKey),
              baseQuantity: i.baseQuantity.abs(),
              unitPricePaise: i.unitPricePaiseSnapshot,
              costPricePaise: i.costPricePaiseSnapshot,
            ),
          ),
        );
      _loading = false;
    });
  }

  Future<void> _addProductSheet(
    AppLocalizations l10n,
    List<Product> products,
  ) async {
    final picked = await showModalBottomSheet<Product>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            Text(l10n.tapToAddFromStock, style: TijoriText.headlineSm(ctx)),
            const SizedBox(height: TijoriSpacing.sm),
            for (final p in products)
              ListTile(
                title: Text(
                  CatalogLocalizer.productName(l10n, p.name),
                  style: TijoriText.titleMd(ctx),
                ),
                trailing: Text(
                  p.sellingPricePaise > 0
                      ? formatRate(
                          p.sellingPricePaise,
                          MeasureUnit.fromKey(p.unitKey).rateLabel,
                        )
                      : 'Price pending',
                  style: TijoriText.labelMd(ctx),
                ),
                onTap: () => Navigator.pop(ctx, p),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    final unit = MeasureUnit.fromKey(picked.unitKey);
    var ratePaise = picked.sellingPricePaise;
    if (ratePaise <= 0) {
      if (!mounted) return;
      final entered = await _askPriceDialog(l10n, picked.name, unit);
      if (entered == null || entered <= 0) return;
      ratePaise = entered;
    }
    setState(() {
      final existing = _lines.indexWhere((l) => l.productId == picked.id);
      if (existing >= 0) {
        _lines[existing].baseQuantity += unit.factor;
      } else {
        _lines.add(
          _EditableBillLine(
            productId: picked.id,
            name: picked.name,
            unit: unit,
            baseQuantity: unit.factor,
            unitPricePaise: ratePaise,
            costPricePaise: picked.costPricePaise,
          ),
        );
      }
    });
  }

  Future<int?> _askPriceDialog(
    AppLocalizations l10n,
    String name,
    MeasureUnit unit,
  ) async {
    final ctrl = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(CatalogLocalizer.productName(l10n, name)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixText: '₹ ',
            labelText: l10n.ratePerUnit(unit.rateLabel),
            hintText: '0.00',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final paise = parseRupeesToPaise(ctrl.text);
              if (paise != null && paise > 0) Navigator.pop(ctx, paise);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return result;
  }

  Future<void> _editLineDialog(
    AppLocalizations l10n,
    _EditableBillLine line,
  ) async {
    final qtyCtrl = TextEditingController(
      text: formatQuantity(line.baseQuantity, line.unit),
    );
    final rateCtrl = TextEditingController(
      text: (line.unitPricePaise / 100).toStringAsFixed(
        line.unitPricePaise % 100 == 0 ? 0 : 2,
      ),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n.editItemTitle(CatalogLocalizer.productName(l10n, line.name)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText:
                    '${l10n.unit} (${line.unit.rateLabel} / ${line.unit.baseLabel})',
              ),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: rateCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                labelText: l10n.ratePerUnit(line.unit.rateLabel),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = parseQuantityToBase(qtyCtrl.text, line.unit);
              final rate = parseRupeesToPaise(rateCtrl.text);
              if (qty != null && qty > 0) line.baseQuantity = qty;
              if (rate != null && rate > 0) line.unitPricePaise = rate;
              Navigator.pop(ctx, true);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    qtyCtrl.dispose();
    rateCtrl.dispose();
    if (saved == true && mounted) setState(() {});
  }

  Future<void> _saveChanges(AppLocalizations l10n) async {
    if (_saving || _bill == null || _lines.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(shopRepositoryProvider);
      await repo.replaceBill(
        originalBillId: _bill!.id,
        paymentMode: _paymentMode,
        customerId: _paymentMode == 'udhaar' ? _customerId : null,
        items: _lines
            .map(
              (l) => BillItemInput(
                productId: l.productId,
                productName: l.name,
                unit: l.unit,
                baseQuantity: l.baseQuantity,
                unitPricePaise: l.unitPricePaise,
                costPricePaise: l.costPricePaise,
              ),
            )
            .toList(),
      );
      for (final l in _lines) {
        if (l.productId != null && l.unitPricePaise > 0) {
          await repo.setProductSellingPriceIfUnset(
            l.productId!,
            l.unitPricePaise,
          );
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.billUpdated),
          backgroundColor: TijoriColors.success,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete(AppLocalizations l10n) async {
    if (_bill == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteBillTitle(_bill!.billNumber)),
        content: Text(l10n.deleteBillBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TijoriColors.danger,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.yesDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(shopRepositoryProvider).reverseBill(_bill!.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.billDeleted)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(productsStreamProvider).value ?? const [];
    final customers = ref.watch(customersStreamProvider).value ?? const [];
    final total = _lines.fold(0, (s, l) => s + l.lineTotalPaise);

    return Scaffold(
      appBar: AppBar(
        title: Text(_bill?.billNumber ?? l10n.edit),
        actions: [
          if (_bill != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: TijoriColors.danger,
              ),
              onPressed: () => _confirmDelete(l10n),
            ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _bill == null
            ? Center(child: Text(_error ?? l10n.noBillsYet))
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(TijoriSpacing.md),
                      children: [
                        Text(
                          l10n.paymentMethod,
                          style: TijoriText.labelMd(context),
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        Row(
                          children: [
                            for (final key in const [
                              'cash',
                              'upi',
                              'udhaar',
                            ]) ...[
                              if (key != 'cash')
                                const SizedBox(width: TijoriSpacing.sm),
                              Expanded(
                                child: ChoiceChip(
                                  label: Center(
                                    child: Text(
                                      CatalogLocalizer.paymentMode(l10n, key),
                                    ),
                                  ),
                                  selected: _paymentMode == key,
                                  selectedColor: TijoriColors.primary,
                                  labelStyle: TijoriText.labelMd(context)
                                      .copyWith(
                                        color: _paymentMode == key
                                            ? TijoriColors.surface
                                            : TijoriColors.primary,
                                      ),
                                  onSelected: (_) {
                                    setState(() {
                                      _paymentMode = key;
                                      if (key == 'udhaar' &&
                                          _customerId == null &&
                                          customers.isNotEmpty) {
                                        _customerId = customers.first.id;
                                      }
                                    });
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (_paymentMode == 'udhaar' &&
                            customers.isNotEmpty) ...[
                          const SizedBox(height: TijoriSpacing.sm),
                          DropdownButtonFormField<String>(
                            initialValue: _customerId ?? customers.first.id,
                            decoration: InputDecoration(
                              labelText: l10n.chooseCustomer,
                            ),
                            items: [
                              for (final c in customers)
                                DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    CatalogLocalizer.customerName(l10n, c.name),
                                  ),
                                ),
                            ],
                            onChanged: (id) => setState(() => _customerId = id),
                          ),
                        ],
                        const SizedBox(height: TijoriSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.itemsTapToUpdate,
                              style: TijoriText.labelMd(context),
                            ),
                            TextButton.icon(
                              onPressed: () => _addProductSheet(l10n, products),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(l10n.addItem),
                            ),
                          ],
                        ),
                        const SizedBox(height: TijoriSpacing.xs),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0; i < _lines.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    color: TijoriColors.hairline,
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: TijoriSpacing.md,
                                    vertical: TijoriSpacing.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () =>
                                              _editLineDialog(l10n, _lines[i]),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                CatalogLocalizer.productName(
                                                  l10n,
                                                  _lines[i].name,
                                                ),
                                                style: TijoriText.titleMd(
                                                  context,
                                                ),
                                              ),
                                              Text(
                                                formatQuantityByRate(
                                                  baseQuantity:
                                                      _lines[i].baseQuantity,
                                                  ratePaise:
                                                      _lines[i].unitPricePaise,
                                                  unit: _lines[i].unit,
                                                ),
                                                style: TijoriText.labelMd(
                                                  context,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle_outline_rounded,
                                        ),
                                        onPressed: () => setState(() {
                                          final next =
                                              _lines[i].baseQuantity -
                                              _lines[i].stepBase;
                                          if (next <= 0) {
                                            _lines.removeAt(i);
                                          } else {
                                            _lines[i].baseQuantity = next;
                                          }
                                        }),
                                      ),
                                      Text(
                                        formatInr(_lines[i].lineTotalPaise),
                                        style: TijoriText.labelLg(context)
                                            .copyWith(
                                              fontFeatures: TijoriText.tabular,
                                            ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle_outline_rounded,
                                        ),
                                        onPressed: () => setState(() {
                                          _lines[i].baseQuantity +=
                                              _lines[i].stepBase;
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: TijoriSpacing.sm),
                          Text(
                            _error!,
                            style: TijoriText.labelMd(context)
                                .copyWith(color: TijoriColors.danger),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(TijoriSpacing.md),
                    decoration: const BoxDecoration(
                      color: TijoriColors.surface,
                      border: Border(
                        top: BorderSide(color: TijoriColors.hairline),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.updatedTotal,
                              style: TijoriText.titleMd(context),
                            ),
                            Text(
                              formatInr(total),
                              style: TijoriText.amountMobile(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        ElevatedButton.icon(
                          onPressed: (_saving || _lines.isEmpty)
                              ? null
                              : () => _saveChanges(l10n),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: Text(_saving ? l10n.saving : l10n.saveChanges),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
