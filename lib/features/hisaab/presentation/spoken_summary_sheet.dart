import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/hisaab/day_report.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../data/repositories/day_report_repository.dart';
import '../../../data/sarvam/sarvam_summary_speaker.dart';
import '../../../l10n/app_localizations.dart';

/// Shows today's full summary and reads it aloud when a Sarvam key is saved.
Future<void> showSpokenSummary(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(shopRepositoryProvider);
  final settings = await repo.getSettings();
  final language = settings?.languageCode ?? 'en';
  final storeId =
      settings?.activeStoreId ?? (await repo.getStores()).firstOrNull?.id;
  if (storeId == null) return;
  final report = await loadDayReport(
    ref.read(appDatabaseProvider),
    repo,
    storeId: storeId,
  );
  if (!context.mounted) return;

  final l10n = AppLocalizations.of(context)!;
  final localizedReport = DayReport(
    totalSalesPaise: report.totalSalesPaise,
    cashPaise: report.cashPaise,
    upiPaise: report.upiPaise,
    udhaarPaise: report.udhaarPaise,
    billCount: report.billCount,
    cancelledBills: report.cancelledBills,
    editedBills: report.editedBills,
    itemsSold: [
      for (final i in report.itemsSold)
        ItemTotal(
          CatalogLocalizer.productName(l10n, i.name),
          i.baseQuantity,
          i.unit,
        ),
    ],
    udhaarGiven: [
      for (final u in report.udhaarGiven)
        NamedAmount(CatalogLocalizer.customerName(l10n, u.name), u.paise),
    ],
    paymentsReceived: [
      for (final p in report.paymentsReceived)
        NamedAmount(CatalogLocalizer.customerName(l10n, p.name), p.paise),
    ],
    stockPurchases: report.stockPurchases,
    stockAdded: [
      for (final s in report.stockAdded)
        ItemTotal(
          CatalogLocalizer.productName(l10n, s.name),
          s.baseQuantity,
          s.unit,
        ),
    ],
    expenses: [
      for (final e in report.expenses)
        NamedAmount(CatalogLocalizer.expenseTitle(l10n, e.name), e.paise),
    ],
    newProducts: [
      for (final p in report.newProducts) CatalogLocalizer.productName(l10n, p),
    ],
    newCustomers: [
      for (final c in report.newCustomers)
        CatalogLocalizer.customerName(l10n, c),
    ],
    lowStock: [
      for (final p in report.lowStock) CatalogLocalizer.productName(l10n, p),
    ],
    profitPaise: report.profitPaise,
    profitIsEstimate: report.profitIsEstimate,
  );
  final speaker = ref.read(summarySpeakerProvider);
  final script = buildSummaryScript(localizedReport, language);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SummarySheet(
      script: script,
      languageCode: summaryTtsLanguage(language),
      speaker: speaker,
    ),
  );
  await speaker?.stop();
}

class _SummarySheet extends StatefulWidget {
  const _SummarySheet({
    required this.script,
    required this.languageCode,
    required this.speaker,
  });

  final String script;
  final String languageCode;
  final SarvamSummarySpeaker? speaker;

  @override
  State<_SummarySheet> createState() => _SummarySheetState();
}

class _SummarySheetState extends State<_SummarySheet> {
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = widget.speaker == null
        ? 'Add your Sarvam key in Settings to hear this.'
        : null;
    if (widget.speaker != null) _play();
  }

  Future<void> _play() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.speaker!.play(
        widget.script,
        languageCode: widget.languageCode,
      );
    } catch (_) {
      _error = 'Could not play audio. Check your internet and Sarvam key.';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.todaysSummary, style: TijoriText.titleMd(context)),
              const SizedBox(height: TijoriSpacing.sm),
              Flexible(
                child: SingleChildScrollView(child: Text(widget.script)),
              ),
              if (_error != null) ...[
                const SizedBox(height: TijoriSpacing.sm),
                Text(_error!, style: TijoriText.labelMd(context)),
              ],
              const SizedBox(height: TijoriSpacing.sm),
              Row(
                children: [
                  if (widget.speaker != null) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _play,
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(_loading ? '...' : l10n.listen),
                      ),
                    ),
                    const SizedBox(width: TijoriSpacing.sm),
                    IconButton.outlined(
                      tooltip: l10n.stop,
                      onPressed: widget.speaker!.stop,
                      icon: const Icon(Icons.stop_rounded),
                    ),
                    const SizedBox(width: TijoriSpacing.xs),
                  ] else
                    const Spacer(),
                  IconButton.filled(
                    tooltip: l10n.speakToCreateBill,
                    style: IconButton.styleFrom(
                      backgroundColor: TijoriColors.primary,
                      foregroundColor: TijoriColors.surface,
                    ),
                    onPressed: () {
                      widget.speaker?.stop();
                      Navigator.pop(context);
                      context.push('/listening');
                    },
                    icon: const Icon(Icons.mic_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
