import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bill_row.dart';

/// Shop expenses ledger (linked from Hisaab).
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  Future<void> _expenseDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    Expense? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(
      text: existing == null
          ? ''
          : (existing.amountPaise / 100).toStringAsFixed(
              existing.amountPaise % 100 == 0 ? 0 : 2,
            ),
    );
    var category = existing?.category ?? 'Shop';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? l10n.addExpense : l10n.edit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: l10n.whatDidYouSpendOn),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              TextField(
                controller: amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.amountLabel),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: InputDecoration(labelText: l10n.category),
                items: [
                  DropdownMenuItem(value: 'Shop', child: Text(l10n.catShop)),
                  DropdownMenuItem(
                    value: 'Delivery',
                    child: Text(l10n.catDelivery),
                  ),
                  DropdownMenuItem(
                    value: 'Packaging',
                    child: Text(l10n.catPackaging),
                  ),
                  DropdownMenuItem(value: 'Wages', child: Text(l10n.catWages)),
                  DropdownMenuItem(
                    value: 'Utility',
                    child: Text(l10n.catUtility),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => category = v);
                },
              ),
            ],
          ),
          actions: [
            if (existing != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: TijoriColors.danger,
                ),
                onPressed: () async {
                  await ref
                      .read(shopRepositoryProvider)
                      .softDeleteExpense(existing.id);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(l10n.delete),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final amt = parseRupeesToPaise(amountCtrl.text);
                if (titleCtrl.text.trim().isEmpty || amt == null || amt <= 0) {
                  return;
                }
                final repo = ref.read(shopRepositoryProvider);
                if (existing == null) {
                  await repo.addExpense(
                    title: titleCtrl.text,
                    amountPaise: amt,
                    category: category,
                  );
                } else {
                  await repo.updateExpense(
                    id: existing.id,
                    title: titleCtrl.text,
                    amountPaise: amt,
                    category: category,
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    amountCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final expenses = ref.watch(expensesStreamProvider).value ?? const [];
    final total = expenses.fold(0, (s, e) => s + e.amountPaise);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expenses)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _expenseDialog(context, ref, l10n),
        backgroundColor: TijoriColors.primary,
        foregroundColor: TijoriColors.surface,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addExpense),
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
                    Text(
                      l10n.totalExpenses,
                      style: TijoriText.labelMd(context),
                    ),
                    const SizedBox(height: TijoriSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatInr(total),
                        style: TijoriText.amount(context)
                            .copyWith(color: TijoriColors.danger),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),
            if (expenses.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.lg),
                  child: Text(
                    l10n.noExpensesYet,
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
                    for (var i = 0; i < expenses.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: TijoriColors.hairline),
                      BillRow(
                        title: CatalogLocalizer.expenseTitle(
                          l10n,
                          expenses[i].title,
                        ),
                        subtitle: CatalogLocalizer.category(
                          l10n,
                          expenses[i].category,
                        ),
                        amountText: formatInr(expenses[i].amountPaise),
                        amountColor: TijoriColors.danger,
                        onTap: () => _expenseDialog(
                          context,
                          ref,
                          l10n,
                          existing: expenses[i],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
