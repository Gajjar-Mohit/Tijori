import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/voice_command.dart';
import '../../../core/voice/voice_providers.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';

/// New Stock — Supplier Bill screen matching Stitch "New Stock — Supplier Bill".
class NewStockScreen extends ConsumerStatefulWidget {
  const NewStockScreen({super.key});

  @override
  ConsumerState<NewStockScreen> createState() => _NewStockScreenState();
}

class _EditableStockRow {
  _EditableStockRow({
    required this.product,
    required this.baseQuantity,
    required this.unitCostPaise,
  });

  final Product product;
  int baseQuantity;
  int unitCostPaise;

  MeasureUnit get unit => MeasureUnit.fromKey(product.unitKey);
  int get lineTotalPaise => calculateLinePaise(
    baseQuantity: baseQuantity,
    ratePaise: unitCostPaise,
    unit: unit,
  );
}

class _NewStockScreenState extends ConsumerState<NewStockScreen> {
  final Uuid _uuid = const Uuid();
  late String _idempotencyKey;
  String _supplierName = 'Shreeji Wholesale';
  String _billRef = 'Bill #418';
  List<_EditableStockRow> _rows = [];
  bool _loading = false;
  bool _saving = false;
  bool _isDemoScan = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = _uuid.v4();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scanSupplierBill());
  }

  Future<void> _scanSupplierBill() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reader = ref.read(billPhotoReaderProvider);
      final repo = ref.read(shopRepositoryProvider);
      final catalog = await repo.getProducts();
      final draft = await reader.readSupplierBill();

      final matched = <_EditableStockRow>[];
      for (final ParsedStockRow r in draft.rows) {
        final found = matchByName<Product>(
          query: r.rawName,
          items: catalog,
          termsOf: (p) => [p.name, ...p.aliases.split(',')],
        );
        if (found.isNotEmpty) {
          matched.add(
            _EditableStockRow(
              product: found.first,
              baseQuantity: r.baseQuantity,
              unitCostPaise: r.unitCostPaise,
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _supplierName = draft.supplierName;
        _billRef = draft.billRef;
        _isDemoScan = draft.isDemo;
        _rows = matched;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = AppLocalizations.of(context)!.couldNotReadBillPhoto,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editRow(AppLocalizations l10n, _EditableStockRow row) async {
    final qtyCtrl = TextEditingController(
      text: formatQuantity(row.baseQuantity, row.unit),
    );
    final costCtrl = TextEditingController(
      text: (row.unitCostPaise / 100).toStringAsFixed(
        row.unitCostPaise % 100 == 0 ? 0 : 2,
      ),
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n.editItemTitle(
            CatalogLocalizer.productName(l10n, row.product.name),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              decoration: InputDecoration(
                labelText: '${l10n.unit} (${row.unit.rateLabel})',
              ),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: costCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.costPricePerUnit(row.unit.rateLabel),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _rows.remove(row));
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: TijoriColors.danger),
            child: Text(l10n.remove),
          ),
          ElevatedButton(
            onPressed: () {
              final q = parseQuantityToBase(qtyCtrl.text, row.unit);
              final c = parseRupeesToPaise(costCtrl.text);
              if (q != null && q > 0 && c != null && c > 0) {
                setState(() {
                  row.baseQuantity = q;
                  row.unitCostPaise = c;
                });
              }
              Navigator.pop(ctx);
            },
            child: Text(l10n.update),
          ),
        ],
      ),
    );
    qtyCtrl.dispose();
    costCtrl.dispose();
  }

  Future<void> _saveStock(AppLocalizations l10n) async {
    if (_saving || _rows.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final settings = await ref.read(shopRepositoryProvider).getSettings();
      await ref
          .read(shopRepositoryProvider)
          .saveStockEntry(
            idempotencyKey: _idempotencyKey,
            supplierName: _supplierName,
            billRef: _billRef,
            isDemo: settings?.demoMode ?? false,
            items: _rows
                .map(
                  (r) => StockItemInput(
                    productId: r.product.id,
                    productName: r.product.name,
                    unit: r.unit,
                    baseQuantity: r.baseQuantity,
                    unitCostPaise: r.unitCostPaise,
                  ),
                )
                .toList(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.addedToStockMsg(_rows.length)),
          backgroundColor: TijoriColors.success,
        ),
      );
      context.go('/stock');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalCost = _rows.fold(0, (s, r) => s + r.lineTotalPaise);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.newStock),
            Text(
              '$_supplierName · $_billRef',
              style: TijoriText.labelSm(context),
            ),
          ],
        ),
        actions: [
          if (_isDemoScan)
            Padding(
              padding: const EdgeInsets.only(right: TijoriSpacing.md),
              child: DemoBadge(label: l10n.demo),
            ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(TijoriSpacing.md),
                      children: [
                        Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.receipt_long_rounded,
                              color: TijoriColors.primary,
                            ),
                            title: Text(
                              l10n.supplierBillPhoto,
                              style: TijoriText.titleMd(context),
                            ),
                            subtitle: Text(
                              l10n.itemsTapToEdit(_rows.length),
                              style: TijoriText.labelMd(context),
                            ),
                            trailing: Text(
                              formatInr(totalCost),
                              style: TijoriText.rowAmount(context),
                            ),
                            onTap: _scanSupplierBill,
                          ),
                        ),
                        const SizedBox(height: TijoriSpacing.md),

                        if (_rows.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(TijoriSpacing.lg),
                              child: Column(
                                children: [
                                  Text(
                                    l10n.noItemsScanned,
                                    style: TijoriText.titleMd(context),
                                  ),
                                  const SizedBox(height: TijoriSpacing.sm),
                                  OutlinedButton.icon(
                                    onPressed: _scanSupplierBill,
                                    icon: const Icon(
                                      Icons.document_scanner_outlined,
                                    ),
                                    label: Text(l10n.scanDemoBill),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (var i = 0; i < _rows.length; i++) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      color: TijoriColors.hairline,
                                    ),
                                  ListTile(
                                    minTileHeight: TijoriSpacing.minTouch,
                                    title: Text(
                                      CatalogLocalizer.productName(
                                        l10n,
                                        _rows[i].product.name,
                                      ),
                                      style: TijoriText.titleMd(context),
                                    ),
                                    subtitle: Text(
                                      formatQuantityByRate(
                                        baseQuantity: _rows[i].baseQuantity,
                                        ratePaise: _rows[i].unitCostPaise,
                                        unit: _rows[i].unit,
                                      ),
                                      style: TijoriText.labelMd(context),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          formatInr(_rows[i].lineTotalPaise),
                                          style: TijoriText.rowAmount(context),
                                        ),
                                        const SizedBox(width: TijoriSpacing.xs),
                                        const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: TijoriColors.muted,
                                        ),
                                      ],
                                    ),
                                    onTap: () => _editRow(l10n, _rows[i]),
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
                  Padding(
                    padding: const EdgeInsets.all(TijoriSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => context.push('/listening'),
                          icon: const Icon(Icons.mic_rounded),
                          label: Text(l10n.speakToEditAnything),
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        ElevatedButton.icon(
                          onPressed: (_saving || _rows.isEmpty)
                              ? null
                              : () => _saveStock(l10n),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: Text(
                            _saving ? l10n.adding : l10n.yesAddToStock,
                          ),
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
