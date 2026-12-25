import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/tijori_logo.dart';
import '../../../shared/widgets/voice_dial.dart';

/// Saved confirmation screen matching Stitch "Saved — Bill ₹1,111".
class SavedBillScreen extends ConsumerWidget {
  const SavedBillScreen({super.key, required this.billId});

  final String billId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(shopRepositoryProvider);
    final rawShopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';
    final shopName = CatalogLocalizer.shopName(l10n, rawShopName);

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
                ? l10n.savedCashSummary(
                    items.length,
                    formatInr(bill.cashReceivedPaise),
                    formatInr(bill.changePaise),
                  )
                : l10n.savedModeSummary(
                    items.length,
                    CatalogLocalizer.paymentMode(l10n, bill.paymentMode),
                    bill.billNumber,
                  );

            return Padding(
              padding: const EdgeInsets.all(TijoriSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton.outlined(
                        tooltip: l10n.navCounter,
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/counter');
                          }
                        },
                        icon: Icon(
                          context.canPop()
                              ? Icons.arrow_back_rounded
                              : Icons.home_outlined,
                        ),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      const TijoriLogo(size: 32),
                      const SizedBox(width: TijoriSpacing.sm),
                      Expanded(
                        child: Text(
                          shopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TijoriText.labelMd(context),
                        ),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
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
                              l10n.vaultLocked,
                              style: TijoriText.labelSm(context)
                                  .copyWith(color: TijoriColors.success),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        VoiceDial(
                          state: VoiceDialState.saved,
                          size: TijoriSpacing.dialLarge,
                          showGlow: false,
                          semanticLabel: l10n.billSaved,
                        ),
                        const SizedBox(height: TijoriSpacing.lg),
                        Text(
                          bill.status == 'reversal'
                              ? l10n.billReversed
                              : l10n.billSaved,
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
                    label: Text(l10n.sendOnWhatsApp),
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
                          label: Text(l10n.print),
                        ),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.go('/counter'),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: Text(l10n.nextBill),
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
