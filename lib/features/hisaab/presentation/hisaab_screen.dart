import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/voice_providers.dart';
import '../../../shared/widgets/bill_row.dart';

/// Hisaab screen matching Stitch "Hisaab — Today's summary".
class HisaabScreen extends ConsumerWidget {
  const HisaabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hisaabAsync = ref.watch(dailyHisaabProvider);
    final recentBills = ref.watch(recentBillsStreamProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's summary"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () async {
                final h = hisaabAsync.value;
                if (h == null) return;
                final tts = ref.read(textToSpeechProvider);
                final text =
                    "Today's sales ${formatInr(h.totalSalesPaise)}. Cash ${formatInr(h.cashPaise)}, UPI ${formatInr(h.upiPaise)}, Udhaar ${formatInr(h.udhaarPaise)}. Expenses ${formatInr(h.expensesPaise)}.";
                await tts.speak(text);
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Demo TTS: $text')));
                }
              },
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: const Text('Listen'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: hisaabAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (h) => ListView(
            padding: const EdgeInsets.all(TijoriSpacing.md),
            children: [
              // Total sales + breakdown card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Total sales', style: TijoriText.labelMd(context)),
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
                              label: 'Cash',
                              paise: h.cashPaise,
                              color: TijoriColors.success,
                            ),
                          ),
                          const SizedBox(width: TijoriSpacing.sm),
                          Expanded(
                            child: _BreakdownTile(
                              label: 'UPI',
                              paise: h.upiPaise,
                              color: TijoriColors.primary,
                            ),
                          ),
                          const SizedBox(width: TijoriSpacing.sm),
                          Expanded(
                            child: _BreakdownTile(
                              label: 'Udhaar',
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

              // Expenses row (tappable to manage expenses)
              Card(
                clipBehavior: Clip.antiAlias,
                child: BillRow(
                  title: 'Expenses',
                  subtitle: 'Tap to add or view',
                  amountText: formatInr(h.expensesPaise),
                  amountColor: TijoriColors.danger,
                  onTap: () => context.push('/expenses'),
                ),
              ),
              const SizedBox(height: TijoriSpacing.sm),

              // Estimated profit card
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
                                  ? 'Estimated profit'
                                  : 'Profit',
                              style: TijoriText.titleMd(context),
                            ),
                            if (h.isProfitEstimate)
                              Text(
                                'Some cost prices missing',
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
                  'Attention · Low stock',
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
                          title: h.lowStockProducts[i].name,
                          subtitle: 'Tap to restock',
                          amountText:
                              '${formatQuantity(h.lowStockProducts[i].stockBaseQty, MeasureUnit.fromKey(h.lowStockProducts[i].unitKey))} left',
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
                Text('Recent bills', style: TijoriText.titleMd(context)),
                const SizedBox(height: TijoriSpacing.sm),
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
                              ? 'Reversal · ${recentBills[i].paymentMode.toUpperCase()}'
                              : recentBills[i].paymentMode.toUpperCase(),
                          amountText: formatInr(recentBills[i].totalPaise),
                          amountColor: recentBills[i].status == 'reversal'
                              ? TijoriColors.danger
                              : TijoriColors.primary,
                          onTap: () =>
                              context.push('/saved/${recentBills[i].id}'),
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
                                  tooltip: 'Reverse bill',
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
                                          'Reverse ${recentBills[i].billNumber}?',
                                        ),
                                        content: const Text(
                                          'This creates a reversal entry, restores stock, and updates khata if needed. Originals are never deleted.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text('Reverse'),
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
