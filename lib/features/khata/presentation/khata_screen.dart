import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';

/// Khata / Udhaar screen matching Stitch "Khata — Udhaar".
class KhataScreen extends ConsumerWidget {
  const KhataScreen({super.key});

  Future<void> _recordEntryDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    Customer? customer,
    required String entryType,
  }) async {
    final nameCtrl = TextEditingController(text: customer?.name ?? '');
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          entryType == 'payment' ? l10n.recordPayment : l10n.addCreditUdhaar,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (customer == null) ...[
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l10n.customerName),
              ),
              const SizedBox(height: TijoriSpacing.sm),
            ],
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.amountLabel),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(labelText: l10n.noteOptional),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final amt = parseRupeesToPaise(amountCtrl.text);
              if (amt == null || amt <= 0) return;
              final repo = ref.read(shopRepositoryProvider);
              final target =
                  customer ??
                  (nameCtrl.text.trim().isEmpty
                      ? null
                      : await repo.createCustomer(name: nameCtrl.text));
              if (target == null) return;
              await repo.recordKhataEntry(
                customerId: target.id,
                entryType: entryType,
                amountPaise: amt,
                note: noteCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final customers = ref.watch(customersStreamProvider).value ?? const [];
    final rawShopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';
    final shopName = CatalogLocalizer.shopName(l10n, rawShopName);
    final totalDue = customers
        .where((c) => c.balanceDuePaise > 0)
        .fold(0, (sum, c) => sum + c.balanceDuePaise);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navKhata),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () =>
                  _recordEntryDialog(context, ref, l10n, entryType: 'udhaar'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.addCredit),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.totalDue, style: TijoriText.labelMd(context)),
                        Text(
                          l10n.customerCount(
                            customers
                                .where((c) => c.balanceDuePaise > 0)
                                .length,
                          ),
                          style: TijoriText.labelSm(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatInr(totalDue),
                        style: TijoriText.amount(context).copyWith(
                          color: totalDue > 0
                              ? TijoriColors.danger
                              : TijoriColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            if (customers.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.lg),
                  child: Text(
                    l10n.noCustomersYet,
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
                    for (var i = 0; i < customers.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: TijoriColors.hairline),
                      InkWell(
                        onTap: () => context.push('/khata/${customers[i].id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(TijoriSpacing.md),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      CatalogLocalizer.customerName(
                                        l10n,
                                        customers[i].name,
                                      ),
                                      style: TijoriText.titleMd(context),
                                    ),
                                    const SizedBox(height: TijoriSpacing.xs),
                                    Text(
                                      customers[i].balanceDuePaise > 0
                                          ? l10n.dueAmount(
                                              formatInr(
                                                customers[i].balanceDuePaise,
                                              ),
                                            )
                                          : customers[i].balanceDuePaise < 0
                                          ? l10n.advanceCredit(
                                              formatInr(
                                                customers[i].balanceDuePaise
                                                    .abs(),
                                              ),
                                            )
                                          : l10n.settled,
                                      style: TijoriText.headlineSm(context)
                                          .copyWith(
                                            color:
                                                customers[i].balanceDuePaise > 0
                                                ? TijoriColors.danger
                                                : TijoriColors.success,
                                            fontFeatures: TijoriText.tabular,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (customers[i].balanceDuePaise > 0) ...[
                                IconButton.outlined(
                                  tooltip: l10n.recordPayment,
                                  onPressed: () => _recordEntryDialog(
                                    context,
                                    ref,
                                    l10n,
                                    customer: customers[i],
                                    entryType: 'payment',
                                  ),
                                  icon: const Icon(
                                    Icons.payments_outlined,
                                    color: TijoriColors.success,
                                  ),
                                ),
                                const SizedBox(width: TijoriSpacing.xs),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      BillReceiptHelper.shareReminder(
                                        shopName: shopName,
                                        customer: customers[i],
                                      ),
                                  icon: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.remind),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: TijoriSpacing.md),
            OutlinedButton.icon(
              onPressed: () => context.push('/listening?mode=add_udhaar'),
              icon: const Icon(Icons.mic_rounded),
              label: Text(l10n.addUdhaarByVoiceDemo),
            ),
          ],
        ),
      ),
    );
  }
}
