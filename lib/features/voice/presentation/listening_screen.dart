import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/hisaab/period_report.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/fake_voice_services.dart';
import '../../../core/voice/speech_to_text.dart';
import '../../../core/voice/voice_providers.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bill_row.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../../shared/widgets/doubtful_row.dart';
import '../../../shared/widgets/voice_dial.dart';
import '../../billing/application/bill_draft_controller.dart';
import '../../billing/domain/bill_draft.dart';
import '../../hisaab/presentation/spoken_summary_sheet.dart';
import '../application/pending_action.dart';
import '../application/voice_session_controller.dart';
import 'voice_debug_panel.dart';

/// Unified Voice Listening screen supporting all 5 Stitch listening states:
/// Live Bill, Too Noisy, Ask Price, No Internet, and Mic Off.
class ListeningScreen extends ConsumerStatefulWidget {
  const ListeningScreen({super.key, this.initialScenarioId});

  final String? initialScenarioId;

  @override
  ConsumerState<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends ConsumerState<ListeningScreen>
    with WidgetsBindingObserver {
  bool _asking = false;

  late final VoiceSessionController _session;
  late SpeechToText _stt;

  @override
  void initState() {
    super.initState();
    _session = ref.read(voiceSessionControllerProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = ref.read(voiceSessionControllerProvider.notifier);
      final scenarioId = widget.initialScenarioId;
      if (scenarioId != null && ref.read(speechToTextProvider).isDemo) {
        final match = kFakeVoiceScenarios.where((s) => s.id == scenarioId);
        if (match.isNotEmpty) {
          ctrl.runScenario(match.first);
          return;
        }
      }
      ctrl.startListening().then((_) => _askWhichCustomer());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Nobody is at the screen: close the voice connection.
    if (state == AppLifecycleState.paused) _session.pauseForInput();
  }

  /// One popup at a time, until every unclear name has an answer.
  Future<void> _askWhichCustomer() async {
    if (_asking) return;
    _asking = true;
    while (mounted) {
      final choices = ref.read(voiceSessionControllerProvider).choices;
      if (choices.isEmpty) break;
      final choice = choices.first;
      if (!mounted) break;
      final choiceL10n = AppLocalizations.of(context)!;
      final choiceName = CatalogLocalizer.customerName(
        choiceL10n,
        choice.spokenName,
      );
      // (true, null) is "new customer"; a null result is cancel.
      final picked = await showDialog<(bool, Customer?)>(
        context: context,
        barrierDismissible: false,
        builder: (dialog) => SimpleDialog(
          title: Text('$choiceName?'),
          children: [
            for (final c in choice.matches)
              ListTile(
                title: Text(CatalogLocalizer.customerName(choiceL10n, c.name)),
                subtitle: Text(
                  [
                    if ((c.phone ?? '').isNotEmpty) c.phone!,
                    '${formatInr(c.balanceDuePaise)} ${choiceL10n.udhaar}',
                  ].join(' · '),
                ),
                onTap: () => Navigator.pop(dialog, (true, c)),
              ),
            if (choice.canAddNew)
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_rounded),
                title: Text('${choiceL10n.customerName}: "$choiceName"'),
                onTap: () => Navigator.pop(dialog, (true, null)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(choiceL10n.cancel),
            ),
          ],
        ),
      );
      if (picked == null) {
        await _session.dismissChoice(choice);
      } else {
        await _session.pickCustomer(choice, picked.$2);
      }
    }
    _asking = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_session.cancelListening(_stt));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(voiceSessionControllerProvider);
    final draft = ref.watch(billDraftControllerProvider);
    final stt = ref.watch(speechToTextProvider);
    _stt = stt;
    final isSttDemo = stt.isDemo;

    ref.listen<VoiceSessionState>(voiceSessionControllerProvider, (prev, next) {
      if (next.summaryRequestedSeq != (prev?.summaryRequestedSeq ?? 0)) {
        if (mounted) {
          unawaited(showSpokenSummary(context, ref));
        }
        return;
      }
      if (next.choices.isNotEmpty) unawaited(_askWhichCustomer());
      final target = next.pendingNavigateTo;
      if (target != null) {
        ref
            .read(voiceSessionControllerProvider.notifier)
            .clearPendingNavigation();
        if (mounted) {
          if (target == '/confirm' || target == '/manual-entry') {
            context.pushReplacement(target);
          } else {
            context.go(target);
          }
        }
      }
    });

    if (session.mode == VoiceSessionMode.micOff) {
      return _MicOffView(
        message: session.message,
        onEnable: () =>
            ref.read(voiceSessionControllerProvider.notifier).startListening(),
        onManual: () => context.pushReplacement('/manual-entry'),
      );
    }

    if (session.mode == VoiceSessionMode.offline) {
      return _OfflineRedirectView(
        message: session.message,
        onManual: () => context.pushReplacement('/manual-entry?offline=1'),
        onRetry: () =>
            ref.read(voiceSessionControllerProvider.notifier).startListening(),
      );
    }

    final isNoisy = session.mode == VoiceSessionMode.tooNoisy;
    final needsAnswer =
        session.mode == VoiceSessionMode.needsAnswer || draft.hasDoubts;

    final modeText = switch (session.mode) {
      VoiceSessionMode.tooNoisy => l10n.tooNoisy,
      VoiceSessionMode.thinking => l10n.thinking,
      VoiceSessionMode.needsAnswer =>
        draft.lines.any((l) => l.unitPricePaise <= 0)
            ? l10n.priceNotFound
            : l10n.needsAnswer,
      VoiceSessionMode.actionResult => l10n.done,
      _ => l10n.listening,
    };

    final badgeText = session.micPaused
        ? 'Mic paused'
        : session.unrecognized
        ? 'Not understood'
        : modeText;

    final dialState = session.micPaused
        ? VoiceDialState.idle
        : switch (session.mode) {
            VoiceSessionMode.tooNoisy ||
            VoiceSessionMode.needsAnswer => VoiceDialState.needsAnswer,
            VoiceSessionMode.thinking => VoiceDialState.thinking,
            VoiceSessionMode.listening => VoiceDialState.listening,
            _ =>
              draft.hasDoubts
                  ? VoiceDialState.needsAnswer
                  : VoiceDialState.idle,
          };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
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
                        Wrap(
                          spacing: TijoriSpacing.xs,
                          runSpacing: TijoriSpacing.xs,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: TijoriSpacing.sm,
                                vertical: TijoriSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isNoisy ||
                                        needsAnswer ||
                                        session.unrecognized)
                                    ? TijoriColors.warningSurface
                                    : TijoriColors.surface,
                                borderRadius: TijoriRadius.fullAll,
                                border: Border.all(
                                  color:
                                      (isNoisy ||
                                          needsAnswer ||
                                          session.unrecognized)
                                      ? TijoriColors.warningBorder
                                      : TijoriColors.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isNoisy
                                        ? Icons.hearing_rounded
                                        : needsAnswer
                                        ? Icons.sell_outlined
                                        : Icons.graphic_eq_rounded,
                                    size: 16,
                                    color: TijoriColors.primary,
                                  ),
                                  const SizedBox(width: TijoriSpacing.xs),
                                  Text(
                                    badgeText,
                                    style: TijoriText.labelSm(context)
                                        .copyWith(color: TijoriColors.primary),
                                  ),
                                ],
                              ),
                            ),
                            if (isSttDemo) DemoBadge(label: l10n.demo),
                          ],
                        ),
                        const SizedBox(height: TijoriSpacing.xs),
                        Text(
                          draft.lines.isEmpty
                              ? l10n.newBill
                              : l10n.newBillItems(draft.lines.length),
                          style: TijoriText.headlineSm(context),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l10n.total, style: TijoriText.labelSm(context)),
                      Text(
                        formatInr(draft.totalPaise),
                        style: TijoriText.amountMobile(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: TijoriSpacing.md,
                  vertical: TijoriSpacing.sm,
                ),
                children: [
                  if (draft.lines.isNotEmpty)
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
                            _buildDraftRow(l10n, draft.lines[i]),
                          ],
                        ],
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(TijoriSpacing.lg),
                        child: Text(
                          l10n.voicePromptHint,
                          textAlign: TextAlign.center,
                          style: TijoriText.body(context)
                              .copyWith(color: TijoriColors.muted),
                        ),
                      ),
                    ),

                  for (final action in session.pending)
                    _PendingCard(action: action),

                  if (session.report != null)
                    _VoiceReportCard(
                      report: session.report!,
                      metric: session.reportMetric,
                      sortByQty: session.reportSortByQty,
                      onDismiss: () => ref
                          .read(voiceSessionControllerProvider.notifier)
                          .dismissReport(),
                      onOpenHisaab: () => context.go('/hisaab'),
                    ),

                  const SizedBox(height: TijoriSpacing.md),

                  if (isNoisy)
                    Container(
                      padding: const EdgeInsets.all(TijoriSpacing.md),
                      decoration: BoxDecoration(
                        color: TijoriColors.warningSurface,
                        borderRadius: TijoriRadius.mdAll,
                        border: Border.all(color: TijoriColors.warningBorder),
                      ),
                      child: Column(
                        children: [
                          Text(
                            l10n.pleaseRepeat,
                            style: TijoriText.headlineSm(context),
                          ),
                          const SizedBox(height: TijoriSpacing.xs),
                          Text(
                            l10n.couldNotHearClearly,
                            textAlign: TextAlign.center,
                            style: TijoriText.body(context),
                          ),
                        ],
                      ),
                    )
                  else if (session.transcript.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(TijoriSpacing.md),
                      decoration: BoxDecoration(
                        color: TijoriColors.surface,
                        borderRadius: TijoriRadius.mdAll,
                        border: Border.all(color: TijoriColors.hairline),
                      ),
                      child: Text(
                        '"${session.transcript}"',
                        textAlign: TextAlign.center,
                        style: TijoriText.bodyLg(context),
                      ),
                    ),

                  if (!isNoisy && session.message.isNotEmpty) ...[
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      CatalogLocalizer.displayText(l10n, session.message),
                      textAlign: TextAlign.center,
                      style: TijoriText.labelMd(context).copyWith(
                        color: (needsAnswer || session.unrecognized)
                            ? TijoriColors.primary
                            : TijoriColors.success,
                      ),
                    ),
                  ],

                  if (session.micPaused) ...[
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      'Mic paused. Answer on screen or tap the mic to speak.',
                      textAlign: TextAlign.center,
                      style: TijoriText.labelSm(context)
                          .copyWith(color: TijoriColors.muted),
                    ),
                  ],

                  if (isSttDemo) const VoiceDebugPanel(),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                TijoriSpacing.md,
                TijoriSpacing.sm,
                TijoriSpacing.md,
                TijoriSpacing.md,
              ),
              child: Row(
                children: [
                  VoiceDial(
                    state: dialState,
                    size: TijoriSpacing.dialMedium,
                    onTap: () {
                      final ctrl = ref.read(
                        voiceSessionControllerProvider.notifier,
                      );
                      if (stt.isListening && !isSttDemo) {
                        ctrl.stopListening();
                      } else {
                        ctrl.startListening();
                      }
                    },
                  ),
                  const SizedBox(width: TijoriSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref
                            .read(voiceSessionControllerProvider.notifier)
                            .stopListening();
                        if (!context.mounted) return;
                        // Stay while a card still waits for a tap.
                        if (ref
                            .read(voiceSessionControllerProvider)
                            .pending
                            .isNotEmpty) {
                          return;
                        }
                        // Read again: the last phrase may have just been added.
                        if (ref
                            .read(billDraftControllerProvider)
                            .lines
                            .isNotEmpty) {
                          context.pushReplacement('/confirm');
                        } else if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/counter');
                        }
                      },
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: Text(l10n.stop),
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

  Widget _buildDraftRow(AppLocalizations l10n, DraftBillLine line) {
    final localizedName = CatalogLocalizer.productName(l10n, line.name);
    final doubt = line.doubt;
    if (doubt != null) {
      final buttons = <DoubtChoiceButton>[];
      Widget? customInput;
      String question = doubt.question;
      if (doubt.kind == DoubtKind.quantityOrUnit) {
        if (doubt.choices.length >= 2) {
          question = l10n.orChoice(
            doubt.choices[0].label,
            doubt.choices[1].label,
          );
        }
        for (final c in doubt.choices) {
          buttons.add(
            DoubtChoiceButton(
              label: c.label,
              onPressed: () => ref
                  .read(billDraftControllerProvider.notifier)
                  .resolveQuantityChoice(line.lineId, c),
            ),
          );
        }
      } else if (doubt.kind == DoubtKind.missingPrice) {
        question = l10n.whatIsPrice;
        customInput = InlinePriceInput(
          unitLabel: line.unit.rateLabel,
          buttonLabel: l10n.save,
          onSubmitted: (paise) => ref
              .read(billDraftControllerProvider.notifier)
              .setAndPersistLinePrice(line.lineId, paise),
        );
      } else {
        for (final c in doubt.itemChoices) {
          buttons.add(
            DoubtChoiceButton(
              label: CatalogLocalizer.productName(l10n, c.name),
              onPressed: () => ref
                  .read(billDraftControllerProvider.notifier)
                  .resolveProductChoice(line.lineId, c),
            ),
          );
        }
      }
      return DoubtfulRow(
        title:
            '$localizedName · ${formatQuantity(line.baseQuantity, line.unit)}',
        question: question,
        amountText: line.unitPricePaise > 0
            ? formatInr(line.lineTotalPaise)
            : '₹—',
        choices: buttons,
        customInput: customInput,
        onRemove: () => ref
            .read(billDraftControllerProvider.notifier)
            .removeLine(line.lineId),
      );
    }

    return BillRow(
      title: localizedName,
      subtitle: formatQuantityByRate(
        baseQuantity: line.baseQuantity,
        ratePaise: line.unitPricePaise,
        unit: line.unit,
      ),
      amountText: formatInr(line.lineTotalPaise),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatInr(line.lineTotalPaise),
            style: TijoriText.rowAmount(context)
                .copyWith(color: TijoriColors.primary),
          ),
          IconButton(
            tooltip: l10n.remove,
            visualDensity: VisualDensity.compact,
            onPressed: () => ref
                .read(billDraftControllerProvider.notifier)
                .removeLine(line.lineId),
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: TijoriColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingCard extends ConsumerWidget {
  const _PendingCard({required this.action});

  final PendingAction action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.read(voiceSessionControllerProvider.notifier);
    return Card(
      key: ValueKey(action.id),
      margin: const EdgeInsets.only(top: TijoriSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(TijoriSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              CatalogLocalizer.displayText(l10n, action.title),
              style: TijoriText.titleMd(context),
            ),
            const SizedBox(height: TijoriSpacing.xs),
            Text(
              CatalogLocalizer.displayText(l10n, action.detail),
              style: TijoriText.body(context),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            Row(
              children: [
                TextButton(
                  onPressed: () => session.dismissPending(action.id),
                  child: Text(l10n.cancel),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => session.confirmPending(action.id),
                  child: Text(l10n.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MicOffView extends StatelessWidget {
  const _MicOffView({
    required this.message,
    required this.onEnable,
    required this.onManual,
  });

  final String message;
  final VoidCallback onEnable;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.outlined(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: TijoriSpacing.sm,
                      vertical: TijoriSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: TijoriColors.surface,
                      borderRadius: TijoriRadius.fullAll,
                      border: Border.all(color: TijoriColors.dangerBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.mic_off_rounded,
                          size: 16,
                          color: TijoriColors.danger,
                        ),
                        const SizedBox(width: TijoriSpacing.xs),
                        Text(
                          l10n.micIsOff,
                          style: TijoriText.labelSm(context)
                              .copyWith(color: TijoriColors.danger),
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
                      state: VoiceDialState.micOff,
                      size: 144,
                      showGlow: false,
                      semanticLabel: l10n.micIsOff,
                    ),
                    const SizedBox(height: TijoriSpacing.lg),
                    Text(
                      l10n.turnOnMicrophone,
                      textAlign: TextAlign.center,
                      style: TijoriText.headline(context),
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      l10n.micPermissionBody,
                      textAlign: TextAlign.center,
                      style: TijoriText.body(context)
                          .copyWith(color: TijoriColors.muted),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onEnable,
                icon: const Icon(Icons.mic_rounded),
                label: Text(l10n.turnOnMicrophone),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              OutlinedButton(
                onPressed: onManual,
                child: Text(l10n.enterManually),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineRedirectView extends StatelessWidget {
  const _OfflineRedirectView({
    required this.message,
    required this.onManual,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onManual;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.outlined(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 64,
                      color: TijoriColors.danger,
                    ),
                    const SizedBox(height: TijoriSpacing.md),
                    Text(l10n.noInternet, style: TijoriText.headline(context)),
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      l10n.noInternetVoiceBody,
                      textAlign: TextAlign.center,
                      style: TijoriText.body(context)
                          .copyWith(color: TijoriColors.muted),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: onManual,
                child: Text(l10n.enterBillManually),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              OutlinedButton(
                onPressed: onRetry,
                child: Text(l10n.tryVoiceAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceReportCard extends StatelessWidget {
  const _VoiceReportCard({
    required this.report,
    required this.metric,
    required this.sortByQty,
    required this.onDismiss,
    required this.onOpenHisaab,
  });

  final PeriodReport report;
  final ReportMetric metric;
  final bool sortByQty;
  final VoidCallback onDismiss;
  final VoidCallback onOpenHisaab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pct = report.salesChangePercent;
    final primaryAmount = switch (metric) {
      ReportMetric.profit => report.profitPaise,
      ReportMetric.expenses || ReportMetric.topExpenses => report.expensesPaise,
      ReportMetric.topUdhaar => report.topUdhaar.fold<int>(
        0,
        (s, e) => s + e.paise,
      ),
      _ => report.totalSalesPaise,
    };
    final primaryLabel = switch (metric) {
      ReportMetric.profit =>
        report.profitIsEstimate ? 'Estimated profit' : 'Profit',
      ReportMetric.expenses || ReportMetric.topExpenses => 'Expenses',
      ReportMetric.topUdhaar => 'Total udhaar due',
      _ => 'Sales',
    };

    final barRows = _barRows();
    final maxBar = barRows.fold<int>(1, (m, r) => r.value > m ? r.value : m);
    final showTrend =
        barRows.isEmpty &&
        report.dailyTrend.length > 1 &&
        report.dailyTrend.any((b) => b.salesPaise > 0);
    final maxDay = report.dailyTrend.fold<int>(
      1,
      (m, b) => b.salesPaise > m ? b.salesPaise : m,
    );

    return Padding(
      padding: const EdgeInsets.only(top: TijoriSpacing.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${CatalogLocalizer.displayText(l10n, report.range.label)} · ${CatalogLocalizer.displayText(l10n, report.scopeLabel)}',
                      style: TijoriText.labelMd(context)
                          .copyWith(color: TijoriColors.muted),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    formatInr(primaryAmount),
                    style: TijoriText.headline(context)
                        .copyWith(fontFeatures: TijoriText.tabular),
                  ),
                  const SizedBox(width: TijoriSpacing.sm),
                  Text(primaryLabel, style: TijoriText.labelSm(context)),
                  if (pct != null &&
                      metric != ReportMetric.topUdhaar &&
                      metric != ReportMetric.expenses &&
                      metric != ReportMetric.topExpenses) ...[
                    const SizedBox(width: TijoriSpacing.xs),
                    Text(
                      '${pct > 0 ? '+' : ''}$pct%',
                      style: TijoriText.labelSm(context).copyWith(
                        color: pct >= 0
                            ? TijoriColors.success
                            : TijoriColors.danger,
                      ),
                    ),
                  ],
                ],
              ),
              if (barRows.isNotEmpty) ...[
                const SizedBox(height: TijoriSpacing.sm),
                for (final row in barRows) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          CatalogLocalizer.displayText(l10n, row.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TijoriText.labelMd(context),
                        ),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      Text(
                        row.trailing,
                        style: TijoriText.labelMd(context)
                            .copyWith(fontFeatures: TijoriText.tabular),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: TijoriRadius.fullAll,
                    child: LinearProgressIndicator(
                      value: (row.value / maxBar).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: TijoriColors.neutral,
                      valueColor: const AlwaysStoppedAnimation(
                        TijoriColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: TijoriSpacing.sm),
                ],
              ] else if (showTrend) ...[
                const SizedBox(height: TijoriSpacing.sm),
                SizedBox(
                  height: 44,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final bucket in report.dailyTrend.take(14))
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Container(
                              height: bucket.salesPaise <= 0
                                  ? 4
                                  : (4 + 38 * (bucket.salesPaise / maxDay)),
                              decoration: BoxDecoration(
                                color: bucket.salesPaise <= 0
                                    ? TijoriColors.hairline
                                    : TijoriColors.secondary,
                                borderRadius: TijoriRadius.smAll,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: TijoriSpacing.xs),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onOpenHisaab,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text(l10n.navHisaab),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<({String label, String trailing, int value})> _barRows() {
    switch (metric) {
      case ReportMetric.topItems:
        final sorted = [...report.topItems]
          ..sort(
            (a, b) => sortByQty
                ? b.baseQuantity.compareTo(a.baseQuantity)
                : b.revenuePaise.compareTo(a.revenuePaise),
          );
        return [
          for (final item in sorted.take(5))
            (
              label: item.name,
              trailing:
                  '${formatInr(item.revenuePaise)} · ${formatQuantity(item.baseQuantity, item.unit)}',
              value: sortByQty ? item.baseQuantity : item.revenuePaise,
            ),
        ];
      case ReportMetric.expenses:
      case ReportMetric.topExpenses:
        return [
          for (final e in report.topExpenses.take(5))
            (label: e.name, trailing: formatInr(e.paise), value: e.paise),
        ];
      case ReportMetric.topUdhaar:
        return [
          for (final u in report.topUdhaar.take(5))
            (label: u.name, trailing: formatInr(u.paise), value: u.paise),
        ];
      case ReportMetric.storeBreakdown:
        return [
          for (final s in report.byStore.take(5))
            (
              label: s.storeName,
              trailing: '${formatInr(s.salesPaise)} · ${s.billCount}',
              value: s.salesPaise,
            ),
        ];
      default:
        if (report.allStores && report.byStore.length > 1) {
          return [
            for (final s in report.byStore.take(5))
              (
                label: s.storeName,
                trailing: formatInr(s.salesPaise),
                value: s.salesPaise,
              ),
          ];
        }
        return const [];
    }
  }
}
