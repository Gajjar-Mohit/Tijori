import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/share/bill_receipt.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bill_row.dart';

/// `[03.1 Khata]` Customer Ledger screen with balance due, inline payment/credit
/// form, WhatsApp reminder, and chronological transaction history.
class CustomerLedgerScreen extends ConsumerStatefulWidget {
  const CustomerLedgerScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerLedgerScreen> createState() =>
      _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends ConsumerState<CustomerLedgerScreen> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _entryType = 'payment';
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    final amt = parseRupeesToPaise(_amountCtrl.text);
    if (_saving || amt == null || amt <= 0) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(shopRepositoryProvider)
          .recordKhataEntry(
            customerId: widget.customerId,
            entryType: _entryType,
            amountPaise: amt,
            note: _noteCtrl.text,
          );
      _amountCtrl.clear();
      _noteCtrl.clear();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editCustomerDialog(
    AppLocalizations l10n,
    Customer customer,
  ) async {
    final nameCtrl = TextEditingController(text: customer.name);
    final phoneCtrl = TextEditingController(text: customer.phone ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.edit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: l10n.customerName),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone (optional)'),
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
              if (nameCtrl.text.trim().isEmpty) return;
              await ref
                  .read(shopRepositoryProvider)
                  .updateCustomer(
                    id: customer.id,
                    name: nameCtrl.text,
                    phone: phoneCtrl.text,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(shopRepositoryProvider);
    final rawShopName =
        ref.watch(settingsStreamProvider).value?.shopName ??
        'Shree Ganesh Kirana';
    final shopName = CatalogLocalizer.shopName(l10n, rawShopName);

    return StreamBuilder<Customer?>(
      stream: repo.watchCustomer(widget.customerId),
      builder: (context, custSnap) {
        final customer = custSnap.data;
        if (customer == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.customerLedger)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(CatalogLocalizer.customerName(l10n, customer.name)),
                Text(l10n.customerLedger, style: TijoriText.labelSm(context)),
              ],
            ),
            actions: [
              IconButton(
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editCustomerDialog(l10n, customer),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(TijoriSpacing.md),
              children: [
                // Balance due card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(TijoriSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.totalDue, style: TijoriText.labelMd(context)),
                        const SizedBox(height: TijoriSpacing.xs),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            formatInr(customer.balanceDuePaise),
                            style: TijoriText.amount(context).copyWith(
                              color: customer.balanceDuePaise > 0
                                  ? TijoriColors.danger
                                  : TijoriColors.success,
                            ),
                          ),
                        ),
                        if (customer.balanceDuePaise > 0) ...[
                          const SizedBox(height: TijoriSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () => BillReceiptHelper.shareReminder(
                              shopName: shopName,
                              customer: customer,
                            ),
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 18,
                            ),
                            label: Text(l10n.sendReminder),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: TijoriSpacing.md),

                // Inline Payment (-) / Add Credit (+) card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(TijoriSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: Center(child: Text(l10n.paymentMinus)),
                                selected: _entryType == 'payment',
                                selectedColor: TijoriColors.success,
                                labelStyle: TijoriText.labelMd(context)
                                    .copyWith(
                                      color: _entryType == 'payment'
                                          ? TijoriColors.surface
                                          : TijoriColors.primary,
                                    ),
                                onSelected: (_) =>
                                    setState(() => _entryType = 'payment'),
                              ),
                            ),
                            const SizedBox(width: TijoriSpacing.sm),
                            Expanded(
                              child: ChoiceChip(
                                label: Center(child: Text(l10n.addCreditPlus)),
                                selected: _entryType == 'udhaar',
                                selectedColor: TijoriColors.primary,
                                labelStyle: TijoriText.labelMd(context)
                                    .copyWith(
                                      color: _entryType == 'udhaar'
                                          ? TijoriColors.surface
                                          : TijoriColors.primary,
                                    ),
                                onSelected: (_) =>
                                    setState(() => _entryType = 'udhaar'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        TextField(
                          controller: _amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.amountLabel,
                          ),
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        TextField(
                          controller: _noteCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.noteOptional,
                          ),
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        ElevatedButton(
                          onPressed: _saving ? null : _saveEntry,
                          child: Text(l10n.save),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: TijoriSpacing.md),

                // History list
                Text(l10n.history, style: TijoriText.titleMd(context)),
                const SizedBox(height: TijoriSpacing.sm),
                StreamBuilder<List<KhataEntry>>(
                  stream: repo.watchKhataEntriesForCustomer(widget.customerId),
                  builder: (context, histSnap) {
                    final entries = histSnap.data ?? const [];
                    if (entries.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(TijoriSpacing.lg),
                          child: Text(
                            l10n.noLedgerHistory,
                            textAlign: TextAlign.center,
                            style: TijoriText.body(context)
                                .copyWith(color: TijoriColors.muted),
                          ),
                        ),
                      );
                    }
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: TijoriColors.hairline,
                              ),
                            BillRow(
                              title: CatalogLocalizer.khataNote(
                                l10n,
                                entries[i].note,
                                entries[i].entryType,
                              ),
                              subtitle: DateFormat.MMMd().add_jm().format(
                                entries[i].createdAt,
                              ),
                              amountText:
                                  '${entries[i].amountDeltaPaise > 0 ? '+' : ''}${formatInr(entries[i].amountDeltaPaise)}',
                              amountColor: entries[i].amountDeltaPaise > 0
                                  ? TijoriColors.danger
                                  : TijoriColors.success,
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
