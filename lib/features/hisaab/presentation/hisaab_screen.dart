import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../l10n/app_localizations.dart';
import 'spoken_summary_sheet.dart';
import '../../../shared/widgets/bill_row.dart';

/// Hisaab screen matching Stitch "Hisaab — Today's summary".
class HisaabScreen extends ConsumerStatefulWidget {
  const HisaabScreen({super.key, this.autoSpeak = false});

  final bool autoSpeak;

  @override
  ConsumerState<HisaabScreen> createState() => _HisaabScreenState();
}

class _HisaabScreenState extends ConsumerState<HisaabScreen> {
  bool _spokeOnLaunch = false;

  @override
  void initState() {
    super.initState();
    _maybeAutoSpeak();
  }

  @override
  void didUpdateWidget(covariant HisaabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoSpeak && !oldWidget.autoSpeak) {
      _spokeOnLaunch = false;
      _maybeAutoSpeak();
    }
  }

  void _maybeAutoSpeak() {
    if (!widget.autoSpeak || _spokeOnLaunch) return;
    _spokeOnLaunch = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showSpokenSummary(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hisaabAsync = ref.watch(dailyHisaabProvider);
    final recentBills = ref.watch(recentBillsStreamProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.todaysSummary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () => showSpokenSummary(context, ref),
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: Text(l10n.listen),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: hisaabAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (h) => ListView(
            padding: const EdgeInsets.all(TijoriSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.totalSales, style: TijoriText.labelMd(context)),
                      const SizedBox(height: TijoriSpacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          formatInr(h.totalSalesPaise),
                          style: TijoriText.amount(context),
                        ),
                      ),
                      const SizedBox(height: TijoriSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: _BreakdownTile(
                              label: l10n.cash,
                              paise: h.cashPaise,
                              color: TijoriColors.success,
                            ),
                          ),
                          const SizedBox(width: TijoriSpacing.sm),
                          Expanded(
                            child: _BreakdownTile(
                              label: l10n.upi,
                              paise: h.upiPaise,
                              color: TijoriColors.primary,
                            ),
                          ),
                          const SizedBox(width: TijoriSpacing.sm),
                          Expanded(
                            child: _BreakdownTile(
                              label: l10n.udhaar,
                              paise: h.udhaarPaise,
                              color: TijoriColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: TijoriSpacing.sm),

              Card(
                clipBehavior: Clip.antiAlias,
                child: BillRow(
                  title: l10n.expenses,
                  subtitle: l10n.tapToAddOrView,
                  amountText: formatInr(h.expensesPaise),
                  amountColor: TijoriColors.danger,
                  onTap: () => context.push('/expenses'),
                ),
              ),
              const SizedBox(height: TijoriSpacing.sm),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.md),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.savings_outlined,
                        color: TijoriColors.success,
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.isProfitEstimate
                                  ? l10n.estimatedProfit
                                  : l10n.profit,
                              style: TijoriText.titleMd(context),
                            ),
                            if (h.isProfitEstimate)
                              Text(
                                l10n.someCostPricesMissing,
                                style: TijoriText.labelSm(context),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        formatInr(h.estimatedProfitPaise),
                        style: TijoriText.rowAmount(context).copyWith(
                          color: h.estimatedProfitPaise >= 0
                              ? TijoriColors.success
                              : TijoriColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (h.lowStockProducts.isNotEmpty) ...[
                const SizedBox(height: TijoriSpacing.md),
                Text(
                  l10n.attentionLowStock,
                  style: TijoriText.titleMd(context),
                ),
                const SizedBox(height: TijoriSpacing.sm),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < h.lowStockProducts.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            color: TijoriColors.hairline,
                          ),
                        BillRow(
                          title: CatalogLocalizer.productName(
                            l10n,
                            h.lowStockProducts[i].name,
                          ),
                          subtitle: l10n.tapToRestock,
                          amountText: l10n.leftQty(
                            formatQuantity(
                              h.lowStockProducts[i].stockBaseQty,
                              MeasureUnit.fromKey(
                                h.lowStockProducts[i].unitKey,
                              ),
                            ),
                          ),
                          amountColor: TijoriColors.danger,
                          onTap: () => context.go('/stock'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              if (recentBills.isNotEmpty) ...[
                const SizedBox(height: TijoriSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.recentBills, style: TijoriText.titleMd(context)),
                    TextButton(
                      onPressed: () => context.push('/bills'),
                      child: Text(l10n.seeAllBills),
                    ),
                  ],
                ),
                const SizedBox(height: TijoriSpacing.xs),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < recentBills.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            color: TijoriColors.hairline,
                          ),
                        BillRow(
                          title: recentBills[i].billNumber,
                          subtitle: recentBills[i].status == 'reversal'
                              ? '${l10n.reversal} · ${CatalogLocalizer.paymentMode(l10n, recentBills[i].paymentMode)}'
                              : CatalogLocalizer.paymentMode(
                                  l10n,
                                  recentBills[i].paymentMode,
                                ),
                          amountText: formatInr(recentBills[i].totalPaise),
                          amountColor: recentBills[i].status == 'reversal'
                              ? TijoriColors.danger
                              : TijoriColors.primary,
                          onTap: () => recentBills[i].status == 'completed'
                              ? context.push('/bills/${recentBills[i].id}')
                              : context.push('/saved/${recentBills[i].id}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatInr(recentBills[i].totalPaise),
                                style: TijoriText.rowAmount(context).copyWith(
                                  color: recentBills[i].status == 'reversal'
                                      ? TijoriColors.danger
                                      : TijoriColors.primary,
                                ),
                              ),
                              if (recentBills[i].status == 'completed')
                                IconButton(
                                  tooltip: l10n.reverseBill,
                                  icon: const Icon(
                                    Icons.undo_rounded,
                                    size: 20,
                                    color: TijoriColors.muted,
                                  ),
                                  onPressed: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text(
                                          l10n.reverseBillTitle(
                                            recentBills[i].billNumber,
                                          ),
                                        ),
                                        content: Text(l10n.reverseBillBody),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: Text(l10n.cancel),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: Text(l10n.reverse),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirmed == true) {
                                      await ref
                                          .read(shopRepositoryProvider)
                                          .reverseBill(recentBills[i].id);
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownTile extends StatelessWidget {
  const _BreakdownTile({
    required this.label,
    required this.paise,
    required this.color,
  });

  final String label;
  final int paise;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TijoriSpacing.sm),
      decoration: BoxDecoration(
        color: TijoriColors.neutral,
        borderRadius: TijoriRadius.smAll,
        border: Border.all(color: TijoriColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TijoriText.labelSm(context)),
          const SizedBox(height: TijoriSpacing.xs),
          Text(
            formatInr(paise),
            style: TijoriText.labelLg(context)
                .copyWith(color: color, fontFeatures: TijoriText.tabular),
          ),
        ],
      ),
    );
  }
}
