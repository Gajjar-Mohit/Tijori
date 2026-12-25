import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../data/database/app_database.dart';

/// Khata / Udhaar screen matching Stitch "Khata — Udhaar".
class KhataScreen extends ConsumerWidget {
  const KhataScreen({super.key});

  Future<void> _recordEntryDialog(
    BuildContext context,
    WidgetRef ref, {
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
          entryType == 'payment' ? 'Record payment' : 'Add credit (Udhaar)',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (customer == null) ...[
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Customer name'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
            ],
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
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
            child: const Text('Save'),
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
    final customers = ref.watch(customersStreamProvider).value ?? const [];
    final shopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';
    final totalDue = customers.fold(0, (sum, c) => sum + c.balanceDuePaise);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khata'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () =>
                  _recordEntryDialog(context, ref, entryType: 'udhaar'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add credit'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            // Total due hero card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total due', style: TijoriText.labelMd(context)),
                        Text(
                          '${customers.where((c) => c.balanceDuePaise > 0).length} customers',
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
                    'No customers yet. Add credit to start a khata.',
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
                      Padding(
                        padding: const EdgeInsets.all(TijoriSpacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customers[i].name,
                                    style: TijoriText.titleMd(context),
                                  ),
                                  const SizedBox(height: TijoriSpacing.xs),
                                  Text(
                                    customers[i].balanceDuePaise > 0
                                        ? '${formatInr(customers[i].balanceDuePaise)} due'
                                        : 'Settled',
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
                                tooltip: 'Record payment',
                                onPressed: () => _recordEntryDialog(
                                  context,
                                  ref,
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
                                label: const Text('Remind'),
                              ),
                            ],
                          ],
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
              label: const Text('Add udhaar by voice (Demo)'),
            ),
          ],
        ),
      ),
    );
  }
}
