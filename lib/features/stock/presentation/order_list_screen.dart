import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/shop_agent.dart';
import '../../../l10n/app_localizations.dart';
import '../../voice/application/voice_session_controller.dart';

class _OrderRow {
  _OrderRow({
    required this.name,
    required this.unit,
    required this.orderQtyBase,
    this.stockLeftBase,
  });

  final String name;
  final MeasureUnit unit;
  int orderQtyBase;
  final int? stockLeftBase;

  int get stepBase => unit == MeasureUnit.count ? 1 : 5000;
}

/// `[02.2 Stock]` Supplier Order List pre-populated with low-stock items,
/// quantity steppers, manual item add, and WhatsApp share.
class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  final List<_OrderRow> _rows = [];
  bool _initialized = false;
  final _nameCtrl = TextEditingController();
  MeasureUnit _newUnit = MeasureUnit.weight;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  /// Puts dictated items on the list, replacing a low-stock suggestion.
  void _addSpoken(List<SpokenItem> items) {
    for (final item in items) {
      final unit = item.unit ?? MeasureUnit.count;
      _rows.removeWhere((r) => r.name.toLowerCase() == item.name.toLowerCase());
      _rows.add(
        _OrderRow(
          name: item.name,
          unit: unit,
          orderQtyBase:
              item.baseQuantity ?? (unit == MeasureUnit.count ? 10 : 10000),
        ),
      );
    }
  }

  void _addManualItem() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _rows.add(
        _OrderRow(
          name: name,
          unit: _newUnit,
          orderQtyBase: _newUnit == MeasureUnit.count ? 10 : 10000,
        ),
      );
      _nameCtrl.clear();
    });
  }

  Future<void> _share(AppLocalizations l10n, String shopName) async {
    final buf = StringBuffer()
      ..writeln('*$shopName — ${l10n.orderList}*')
      ..writeln('-------------------------');
    for (final r in _rows) {
      buf.writeln(
        '- ${CatalogLocalizer.productName(l10n, r.name)}: ${formatQuantity(r.orderQtyBase, r.unit)}',
      );
    }
    await SharePlus.instance.share(
      ShareParams(
        text: buf.toString(),
        subject: '$shopName — ${l10n.orderList}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(productsStreamProvider).value ?? const [];
    final rawShopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';
    final shopName = CatalogLocalizer.shopName(l10n, rawShopName);

    if (!_initialized && products.isNotEmpty) {
      final low = products
          .where((p) => p.stockBaseQty <= p.lowStockThresholdBaseQty)
          .toList();
      for (final p in low) {
        final unit = MeasureUnit.fromKey(p.unitKey);
        final defaultQty = p.name.toLowerCase() == 'cheeni'
            ? 50000
            : (p.name.toLowerCase() == 'tel'
                  ? 30000
                  : (unit == MeasureUnit.count ? 20 : 25000));
        _rows.add(
          _OrderRow(
            name: p.name,
            unit: unit,
            orderQtyBase: defaultQty,
            stockLeftBase: p.stockBaseQty,
          ),
        );
      }
      _initialized = true;
      _addSpoken(ref.read(voiceOrderItemsProvider));
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/stock'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.orderList),
            Text(
              l10n.lowStockCount(_rows.length),
              style: TijoriText.labelSm(context),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                children: [
                  if (_rows.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(TijoriSpacing.lg),
                        child: Text(
                          l10n.noOrderItems,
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
                          for (var i = 0; i < _rows.length; i++) ...[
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          CatalogLocalizer.productName(
                                            l10n,
                                            _rows[i].name,
                                          ),
                                          style: TijoriText.titleMd(context),
                                        ),
                                        if (_rows[i].stockLeftBase != null)
                                          Text(
                                            l10n.leftQty(
                                              formatQuantity(
                                                _rows[i].stockLeftBase!,
                                                _rows[i].unit,
                                              ),
                                            ),
                                            style: TijoriText.labelSm(context)
                                                .copyWith(
                                                  color: TijoriColors.danger,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline_rounded,
                                    ),
                                    onPressed: () => setState(() {
                                      final next =
                                          _rows[i].orderQtyBase -
                                          _rows[i].stepBase;
                                      if (next <= 0) {
                                        _rows.removeAt(i);
                                      } else {
                                        _rows[i].orderQtyBase = next;
                                      }
                                    }),
                                  ),
                                  Text(
                                    formatQuantity(
                                      _rows[i].orderQtyBase,
                                      _rows[i].unit,
                                    ),
                                    style: TijoriText.labelLg(context).copyWith(
                                      fontFeatures: TijoriText.tabular,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline_rounded,
                                    ),
                                    onPressed: () => setState(() {
                                      _rows[i].orderQtyBase +=
                                          _rows[i].stepBase;
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: TijoriSpacing.md),

                  // Add item manually
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(TijoriSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.addItemManually,
                            style: TijoriText.titleMd(context),
                          ),
                          const SizedBox(height: TijoriSpacing.sm),
                          TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.productName,
                            ),
                          ),
                          const SizedBox(height: TijoriSpacing.sm),
                          Row(
                            children: [
                              for (final u in MeasureUnit.values) ...[
                                if (u != MeasureUnit.values.first)
                                  const SizedBox(width: TijoriSpacing.sm),
                                Expanded(
                                  child: ChoiceChip(
                                    label: Center(child: Text(u.rateLabel)),
                                    selected: _newUnit == u,
                                    selectedColor: TijoriColors.primary,
                                    labelStyle: TijoriText.labelMd(context)
                                        .copyWith(
                                          color: _newUnit == u
                                              ? TijoriColors.surface
                                              : TijoriColors.primary,
                                        ),
                                    onSelected: (_) =>
                                        setState(() => _newUnit = u),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: TijoriSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: _addManualItem,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.addToList),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: _rows.isEmpty
                        ? null
                        : () => _share(l10n, shopName),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TijoriColors.success,
                    ),
                    icon: const Icon(Icons.share_rounded),
                    label: Text(l10n.sendOnWhatsApp),
                  ),
                  const SizedBox(height: TijoriSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/counter'),
                    icon: const Icon(Icons.home_outlined),
                    label: Text(l10n.navCounter),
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
