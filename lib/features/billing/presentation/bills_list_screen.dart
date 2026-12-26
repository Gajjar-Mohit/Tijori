import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../l10n/app_localizations.dart';

/// `[01.2 Bills]` Bills List — Today's Bills with payment filters, edit, and
/// audit-safe delete (reversal).
class BillsListScreen extends ConsumerStatefulWidget {
  const BillsListScreen({super.key});

  @override
  ConsumerState<BillsListScreen> createState() => _BillsListScreenState();
}

class _BillsListScreenState extends ConsumerState<BillsListScreen> {
  String _filter = 'all';

  Future<void> _confirmDelete(AppLocalizations l10n, BillWithItems row) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteBillTitle(row.bill.billNumber)),
        content: Text(l10n.deleteBillBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TijoriColors.danger,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.yesDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(shopRepositoryProvider).reverseBill(row.bill.id);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.billDeleted)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final billsAsync = ref.watch(billsWithItemsStreamProvider);
    final reversedIds = ref.watch(reversedBillIdsProvider).value ?? const {};
    final customers = ref.watch(customersStreamProvider).value ?? const [];
    final customerNames = {for (final c in customers) c.id: c.name};

    final allRows = (billsAsync.value ?? const [])
        .where((r) => r.bill.status == 'completed')
        .toList();
    final activeRows = allRows
        .where((r) => !reversedIds.contains(r.bill.id))
        .toList();
    final totalToday = activeRows.fold(0, (s, r) => s + r.bill.totalPaise);

    final filtered = _filter == 'all'
        ? allRows
        : allRows.where((r) => r.bill.paymentMode == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.todaysBills),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TijoriSpacing.md),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/listening'),
              icon: const Icon(Icons.mic_rounded, size: 18),
              label: Text(l10n.newBill),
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
                        Text(
                          l10n.totalBilledToday,
                          style: TijoriText.labelMd(context),
                        ),
                        if (activeRows.isNotEmpty)
                          Text(
                            '${activeRows.first.bill.billNumber} · ${DateFormat.jm().format(activeRows.first.bill.createdAt)}',
                            style: TijoriText.labelSm(context),
                          ),
                      ],
                    ),
                    const SizedBox(height: TijoriSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatInr(totalToday),
                        style: TijoriText.amount(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final key in const ['all', 'cash', 'upi', 'udhaar']) ...[
                    if (key != 'all') const SizedBox(width: TijoriSpacing.sm),
                    ChoiceChip(
                      label: Text(
                        key == 'all'
                            ? l10n.all
                            : CatalogLocalizer.paymentMode(l10n, key),
                      ),
                      selected: _filter == key,
                      selectedColor: TijoriColors.primary,
                      backgroundColor: TijoriColors.surface,
                      labelStyle: TijoriText.labelMd(context).copyWith(
                        color: _filter == key
                            ? TijoriColors.surface
                            : TijoriColors.primary,
                      ),
                      onSelected: (_) => setState(() => _filter = key),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            if (billsAsync.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (filtered.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.lg),
                  child: Text(
                    l10n.noBillsYet,
                    textAlign: TextAlign.center,
                    style: TijoriText.body(context)
                        .copyWith(color: TijoriColors.muted),
                  ),
                ),
              )
            else
              for (final row in filtered)
                _BillCard(
                  row: row,
                  isReversed: reversedIds.contains(row.bill.id),
                  customerName:
                      row.bill.customerId == null ||
                          customerNames[row.bill.customerId] == null
                      ? null
                      : CatalogLocalizer.customerName(
                          l10n,
                          customerNames[row.bill.customerId]!,
                        ),
                  onEdit: () => context.push('/bills/${row.bill.id}'),
                  onDelete: () => _confirmDelete(l10n, row),
                  onViewReceipt: () => context.push('/saved/${row.bill.id}'),
                ),
          ],
        ),
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({
    required this.row,
    required this.isReversed,
    required this.customerName,
    required this.onEdit,
    required this.onDelete,
    required this.onViewReceipt,
  });

  final BillWithItems row;
  final bool isReversed;
  final String? customerName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onViewReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final modeText = CatalogLocalizer.paymentMode(l10n, row.bill.paymentMode);
    final modeLabel = customerName == null
        ? modeText
        : '$modeText · $customerName';
    final previewNames = row.items
        .take(3)
        .map((i) => CatalogLocalizer.productName(l10n, i.productNameSnapshot))
        .join(', ');
    final extra = row.items.length > 3 ? ' +${row.items.length - 3}' : '';
    final timeStr = DateFormat.jm().format(row.bill.createdAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: TijoriSpacing.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isReversed ? onViewReceipt : onEdit,
          child: Padding(
            padding: const EdgeInsets.all(TijoriSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: TijoriSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            row.bill.billNumber,
                            style: TijoriText.titleMd(context),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: TijoriSpacing.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isReversed
                                  ? TijoriColors.dangerSoft
                                  : TijoriColors.neutral,
                              borderRadius: TijoriRadius.fullAll,
                            ),
                            child: Text(
                              isReversed ? l10n.reversed : modeLabel,
                              style: TijoriText.labelSm(context).copyWith(
                                color: isReversed
                                    ? TijoriColors.danger
                                    : TijoriColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatInr(row.bill.totalPaise),
                      style: TijoriText.rowAmount(context).copyWith(
                        color: isReversed
                            ? TijoriColors.muted
                            : TijoriColors.primary,
                        decoration: isReversed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TijoriSpacing.xs),
                Text(
                  '$timeStr · ${l10n.itemCount(row.items.length)}${previewNames.isEmpty ? '' : ' ($previewNames$extra)'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TijoriText.labelMd(context),
                ),
                if (!isReversed) ...[
                  const SizedBox(height: TijoriSpacing.sm),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  const SizedBox(height: TijoriSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(l10n.edit),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      TextButton.icon(
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: TijoriColors.danger,
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: Text(l10n.delete),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
