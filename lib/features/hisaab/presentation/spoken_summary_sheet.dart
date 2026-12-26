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
      cacheScope: report.storeId,
      dataVersion: '${report.dayKey}|${report.dataVersion}',
      speaker: speaker,
    ),
  );
  await speaker?.stop();
}

class _SummarySheet extends StatefulWidget {
  const _SummarySheet({
    required this.script,
    required this.languageCode,
    required this.cacheScope,
    required this.dataVersion,
    required this.speaker,
  });

  final String script;
  final String languageCode;
  final String cacheScope;
  final String dataVersion;
  final SarvamSummarySpeaker? speaker;

  @override
  State<_SummarySheet> createState() => _SummarySheetState();
}

class _SummarySheetState extends State<_SummarySheet> {
  bool _loading = false;
  bool _playing = false;
  bool _fromCache = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _error = widget.speaker == null
        ? "Add your Sarvam key in Settings to hear today's summary."
        : null;
    if (widget.speaker != null) _start();
  }

  Future<void> _start() async {
    final speaker = widget.speaker;
    if (speaker == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cached = await speaker.play(
        widget.script,
        languageCode: widget.languageCode,
        cacheScope: widget.cacheScope,
        dataVersion: widget.dataVersion,
        onComplete: () {
          if (mounted) setState(() => _playing = false);
        },
      );
      if (mounted) {
        setState(() {
          _playing = true;
          _fromCache = cached;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _error = 'Could not play audio. Check your internet and Sarvam key.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _stop() async {
    await widget.speaker?.stop();
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusText = _error != null
        ? _error!
        : _loading
        ? 'Preparing audio…'
        : _playing
        ? (_fromCache ? 'Playing saved summary' : 'Playing…')
        : (_fromCache ? 'Saved on phone · Ready to replay' : 'Ready to play');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          TijoriSpacing.md,
          TijoriSpacing.xs,
          TijoriSpacing.md,
          TijoriSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(l10n.todaysSummary, style: TijoriText.headlineSm(context)),
            const SizedBox(height: TijoriSpacing.lg),
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _playing
                    ? TijoriColors.secondarySoft
                    : TijoriColors.neutral,
                border: Border.all(
                  color: _playing
                      ? TijoriColors.secondary
                      : TijoriColors.border,
                  width: _playing ? 2.5 : 1.5,
                ),
              ),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Icon(
                      _playing
                          ? Icons.graphic_eq_rounded
                          : Icons.volume_up_rounded,
                      size: 40,
                      color: _playing
                          ? TijoriColors.secondary
                          : TijoriColors.primary,
                    ),
            ),
            const SizedBox(height: TijoriSpacing.md),
            Text(
              statusText,
              textAlign: TextAlign.center,
              style: TijoriText.labelMd(context).copyWith(
                color: _error != null
                    ? TijoriColors.danger
                    : TijoriColors.muted,
              ),
            ),
            const SizedBox(height: TijoriSpacing.lg),
            Row(
              children: [
                if (widget.speaker != null) ...[
                  Expanded(
                    child: SizedBox(
                      height: TijoriSpacing.minTouch,
                      child: _playing
                          ? OutlinedButton.icon(
                              onPressed: _stop,
                              icon: const Icon(Icons.stop_rounded),
                              label: Text(l10n.stop),
                            )
                          : ElevatedButton.icon(
                              onPressed: _loading ? null : _start,
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(l10n.listen),
                            ),
                    ),
                  ),
                  const SizedBox(width: TijoriSpacing.sm),
                ] else
                  const Spacer(),
                SizedBox(
                  width: TijoriSpacing.minTouch,
                  height: TijoriSpacing.minTouch,
                  child: IconButton.filled(
                    tooltip: l10n.speakToCreateBill,
                    style: IconButton.styleFrom(
                      backgroundColor: TijoriColors.primary,
                      foregroundColor: TijoriColors.surface,
                    ),
                    onPressed: () {
                      _stop();
                      Navigator.pop(context);
                      context.push('/listening');
                    },
                    icon: const Icon(Icons.mic_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
