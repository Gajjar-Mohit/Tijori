import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';
import '../../../shared/widgets/bill_row.dart';
import '../../../shared/widgets/doubtful_row.dart';
import '../application/bill_draft_controller.dart';
import '../domain/bill_draft.dart';

/// Confirm Bill screen matching Stitch "Confirm — Bill ₹1,111".
class ConfirmBillScreen extends ConsumerStatefulWidget {
  const ConfirmBillScreen({super.key});

  @override
  ConsumerState<ConfirmBillScreen> createState() => _ConfirmBillScreenState();
}

class _ConfirmBillScreenState extends ConsumerState<ConfirmBillScreen> {
  final _cashCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(billDraftControllerProvider);
    if (draft.cashReceivedPaise > 0) {
      _cashCtrl.text = (draft.cashReceivedPaise / 100).toStringAsFixed(
        draft.cashReceivedPaise % 100 == 0 ? 0 : 2,
      );
    }
  }

  @override
  void dispose() {
    _cashCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveBill() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(billDraftControllerProvider.notifier)
          .confirmAndSave(isDemo: false);
      ref.read(billDraftControllerProvider.notifier).reset();
      if (!mounted) return;
      context.go('/saved/${result.bill.id}');
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.toString().replaceFirst(RegExp(r'^[A-Za-z]+:\s*'), ''),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _editLineDialog(DraftBillLine line) async {
    final qtyCtrl = TextEditingController(
      text: formatQuantity(line.baseQuantity, line.unit),
    );
    final priceCtrl = TextEditingController(
      text: line.unitPricePaise > 0
          ? (line.unitPricePaise / 100).toStringAsFixed(
              line.unitPricePaise % 100 == 0 ? 0 : 2,
            )
          : '',
    );

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit ${line.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              decoration: InputDecoration(
                labelText:
                    'Quantity (${line.unit.rateLabel} / ${line.unit.baseLabel})',
              ),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Rate per ${line.unit.rateLabel} (₹)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref
                  .read(billDraftControllerProvider.notifier)
                  .removeLine(line.lineId);
              Navigator.pop(ctx, false);
            },
            style: TextButton.styleFrom(foregroundColor: TijoriColors.danger),
            child: const Text('Remove'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = parseQuantityToBase(qtyCtrl.text, line.unit);
              final price = parseRupeesToPaise(priceCtrl.text);
              final ctrl = ref.read(billDraftControllerProvider.notifier);
              if (qty != null) ctrl.updateLineQuantity(line.lineId, qty);
              if (price != null && price > 0) {
                ctrl.updateLinePrice(line.lineId, price);
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    qtyCtrl.dispose();
    priceCtrl.dispose();
    if (updated == true && mounted) setState(() => _error = null);
  }

  Future<void> _pickCustomer(List<Customer> customers) async {
    final chosen = await showModalBottomSheet<Customer>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            Text(
              'Select customer for Udhaar',
              style: TijoriText.headlineSm(ctx),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            for (final c in customers)
              ListTile(
                title: Text(c.name, style: TijoriText.titleMd(ctx)),
                trailing: Text(
                  'Due ${formatInr(c.balanceDuePaise)}',
                  style: TijoriText.labelMd(ctx)
                      .copyWith(color: TijoriColors.danger),
                ),
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) {
      ref.read(billDraftControllerProvider.notifier).setCustomer(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(billDraftControllerProvider);
    final customers = ref.watch(customersStreamProvider).value ?? const [];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                TijoriSpacing.md,
                TijoriSpacing.md,
                TijoriSpacing.md,
                TijoriSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (draft.hasDoubts)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: TijoriSpacing.sm,
                              vertical: TijoriSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: TijoriColors.warningSurface,
                              borderRadius: TijoriRadius.fullAll,
                              border: Border.all(
                                color: TijoriColors.warningBorder,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.help_outline_rounded,
                                  size: 16,
                                  color: TijoriColors.primary,
                                ),
                                const SizedBox(width: TijoriSpacing.xs),
                                Text(
                                  draft.doubtCount == 1
                                      ? 'One question left'
                                      : '${draft.doubtCount} questions left',
                                  style: TijoriText.labelSm(context)
                                      .copyWith(color: TijoriColors.primary),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: TijoriSpacing.xs),
                        Text(
                          'Confirm bill',
                          style: TijoriText.headlineSm(context),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Total', style: TijoriText.labelSm(context)),
                      Text(
                        formatInr(draft.totalPaise),
                        style: TijoriText.amountMobile(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: TijoriSpacing.md,
                  vertical: TijoriSpacing.sm,
                ),
                children: [
                  if (draft.lines.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(TijoriSpacing.lg),
                        child: Column(
                          children: [
                            Text(
                              'No items in this bill yet.',
                              style: TijoriText.titleMd(context),
                            ),
                            const SizedBox(height: TijoriSpacing.sm),
                            OutlinedButton(
                              onPressed: () => context.push('/manual-entry'),
                              child: const Text('Add items manually'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < draft.lines.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: TijoriColors.hairline,
                              ),
                            _buildLineWidget(draft.lines[i]),
                          ],
                        ],
                      ),
                    ),

                  const SizedBox(height: TijoriSpacing.md),

                  // Payment mode selector
                  Row(
                    children: [
                      for (final mode in PaymentMode.values) ...[
                        if (mode != PaymentMode.values.first)
                          const SizedBox(width: TijoriSpacing.sm),
                        Expanded(
                          child: ChoiceChip(
                            label: Center(child: Text(mode.label)),
                            selected: draft.paymentMode == mode,
                            selectedColor: TijoriColors.primary,
                            labelStyle: TijoriText.labelMd(context).copyWith(
                              color: draft.paymentMode == mode
                                  ? TijoriColors.surface
                                  : TijoriColors.primary,
                            ),
                            onSelected: (_) {
                              ref
                                  .read(billDraftControllerProvider.notifier)
                                  .setPaymentMode(mode);
                              if (mode == PaymentMode.udhaar &&
                                  customers.isNotEmpty) {
                                _pickCustomer(customers);
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: TijoriSpacing.sm),

                  if (draft.paymentMode == PaymentMode.cash)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(TijoriSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Cash received',
                              style: TijoriText.labelMd(context),
                            ),
                            const SizedBox(height: TijoriSpacing.sm),
                            TextField(
                              controller: _cashCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: TijoriText.headlineSm(context)
                                  .copyWith(fontFeatures: TijoriText.tabular),
                              decoration: const InputDecoration(
                                prefixText: '₹ ',
                                hintText: '1200',
                              ),
                              onChanged: (val) {
                                final parsed = parseRupeesToPaise(val) ?? 0;
                                ref
                                    .read(billDraftControllerProvider.notifier)
                                    .setCashReceived(parsed);
                              },
                            ),
                            const SizedBox(height: TijoriSpacing.sm),
                            if (draft.cashReceivedPaise >= draft.totalPaise &&
                                draft.totalPaise > 0)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.payments_outlined,
                                        color: TijoriColors.success,
                                        size: 20,
                                      ),
                                      const SizedBox(width: TijoriSpacing.xs),
                                      Text(
                                        'Change to return',
                                        style: TijoriText.labelMd(
                                          context,
                                        ).copyWith(color: TijoriColors.success),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    formatInr(draft.changePaise),
                                    style: TijoriText.headlineSm(context)
                                        .copyWith(
                                          color: TijoriColors.success,
                                          fontFeatures: TijoriText.tabular,
                                        ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),

                  if (draft.paymentMode == PaymentMode.udhaar)
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.person_outline_rounded,
                          color: TijoriColors.primary,
                        ),
                        title: Text(
                          draft.customerName ?? 'Choose customer',
                          style: TijoriText.titleMd(context),
                        ),
                        subtitle: Text(
                          'Adds ${formatInr(draft.totalPaise)} to Khata',
                          style: TijoriText.labelMd(context),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _pickCustomer(customers),
                      ),
                    ),

                  if (_error != null) ...[
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      _error!,
                      style: TijoriText.labelMd(context)
                          .copyWith(color: TijoriColors.danger),
                    ),
                  ],
                ],
              ),
            ),

            // Footer buttons (matches Stitch Confirm screen)
            Padding(
              padding: const EdgeInsets.all(TijoriSpacing.md),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => context.push('/manual-entry'),
                    child: const Text('Edit'),
                  ),
                  const SizedBox(width: TijoriSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_submitting || !draft.canSave)
                          ? null
                          : _saveBill,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(_submitting ? 'Saving...' : 'Yes, save bill'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineWidget(DraftBillLine line) {
    final doubt = line.doubt;
    if (doubt != null) {
      final buttons = <DoubtChoiceButton>[];
      if (doubt.kind == DoubtKind.quantityOrUnit) {
        for (final choice in doubt.choices) {
          buttons.add(
            DoubtChoiceButton(
              label: choice.label,
              onPressed: () => ref
                  .read(billDraftControllerProvider.notifier)
                  .resolveQuantityChoice(line.lineId, choice),
            ),
          );
        }
      } else if (doubt.kind == DoubtKind.missingPrice) {
        for (final p in doubt.priceChoicesPaise) {
          buttons.add(
            DoubtChoiceButton(
              label: formatInr(p),
              onPressed: () => ref
                  .read(billDraftControllerProvider.notifier)
                  .updateLinePrice(line.lineId, p),
            ),
          );
        }
      } else {
        for (final choice in doubt.itemChoices) {
          buttons.add(
            DoubtChoiceButton(
              label: choice.name,
              onPressed: () => ref
                  .read(billDraftControllerProvider.notifier)
                  .resolveProductChoice(line.lineId, choice),
            ),
          );
        }
      }

      return DoubtfulRow(
        title: line.name,
        question: doubt.question,
        amountText: line.unitPricePaise > 0
            ? formatInr(line.lineTotalPaise)
            : '₹—',
        choices: buttons,
      );
    }

    return BillRow(
      title: line.name,
      subtitle: formatQuantityByRate(
        baseQuantity: line.baseQuantity,
        ratePaise: line.unitPricePaise,
        unit: line.unit,
      ),
      amountText: formatInr(line.lineTotalPaise),
      onTap: () => _editLineDialog(line),
    );
  }
}
