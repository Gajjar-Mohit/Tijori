import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../shared/widgets/tijori_logo.dart';
import '../../../shared/widgets/voice_dial.dart';

/// Saved confirmation screen matching Stitch "Saved — Bill ₹1,111".
class SavedBillScreen extends ConsumerWidget {
  const SavedBillScreen({super.key, required this.billId});

  final int billId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(shopRepositoryProvider);
    final shopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<SavedBillResult?>(
          future: repo.getBillWithItems(billId),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final result = snapshot.data!;
            final bill = result.bill;
            final items = result.items;

            final subtitle =
                bill.paymentMode == 'cash' && bill.cashReceivedPaise > 0
                ? '${items.length} items · Cash ${formatInr(bill.cashReceivedPaise)} · Change ${formatInr(bill.changePaise)}'
                : '${items.length} items · ${bill.paymentMode.toUpperCase()} · ${bill.billNumber}';

            return Padding(
              padding: const EdgeInsets.all(TijoriSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const TijoriLogo(size: 36),
                          const SizedBox(width: TijoriSpacing.sm),
                          Text(shopName, style: TijoriText.labelMd(context)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TijoriSpacing.sm,
                          vertical: TijoriSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: TijoriColors.surface,
                          borderRadius: TijoriRadius.fullAll,
                          border: Border.all(color: TijoriColors.hairline),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.lock_rounded,
                              size: 16,
                              color: TijoriColors.success,
                            ),
                            const SizedBox(width: TijoriSpacing.xs),
                            Text(
                              'Vault locked',
                              style: TijoriText.labelSm(context)
                                  .copyWith(color: TijoriColors.success),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Closed green Voice Dial
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const VoiceDial(
                          state: VoiceDialState.saved,
                          size: TijoriSpacing.dialLarge,
                          showGlow: false,
                        ),
                        const SizedBox(height: TijoriSpacing.lg),
                        Text(
                          bill.status == 'reversal'
                              ? 'Bill reversed'
                              : 'Bill saved',
                          style: TijoriText.headline(context).copyWith(
                            color: bill.status == 'reversal'
                                ? TijoriColors.danger
                                : TijoriColors.success,
                          ),
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        Text(
                          formatInr(bill.totalPaise),
                          style: TijoriText.amount(context),
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TijoriText.body(context)
                              .copyWith(color: TijoriColors.muted),
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  ElevatedButton.icon(
                    onPressed: () => BillReceiptHelper.shareBill(
                      shopName: shopName,
                      bill: bill,
                      items: items,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TijoriColors.success,
                    ),
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Send on WhatsApp'),
                  ),
                  const SizedBox(height: TijoriSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => BillReceiptHelper.printBill(
                            shopName: shopName,
                            bill: bill,
                            items: items,
                          ),
                          icon: const Icon(Icons.print_rounded),
                          label: const Text('Print'),
                        ),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.go('/counter'),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text('Next bill'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
