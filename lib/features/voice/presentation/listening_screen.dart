import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/fake_voice_services.dart';
import '../../../shared/widgets/bill_row.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../../shared/widgets/doubtful_row.dart';
import '../../../shared/widgets/voice_dial.dart';
import '../../billing/application/bill_draft_controller.dart';
import '../../billing/domain/bill_draft.dart';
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

class _ListeningScreenState extends ConsumerState<ListeningScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = ref.read(voiceSessionControllerProvider.notifier);
      final scenarioId = widget.initialScenarioId;
      if (scenarioId != null) {
        final match = kFakeVoiceScenarios.where((s) => s.id == scenarioId);
        if (match.isNotEmpty) {
          ctrl.runScenario(match.first);
          return;
        }
      }
      ctrl.startListening();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(voiceSessionControllerProvider);
    final draft = ref.watch(billDraftControllerProvider);

    ref.listen<VoiceSessionState>(voiceSessionControllerProvider, (_, next) {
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

    final badgeText = switch (session.mode) {
      VoiceSessionMode.tooNoisy => 'Too noisy',
      VoiceSessionMode.thinking => 'Thinking...',
      VoiceSessionMode.needsAnswer =>
        draft.lines.any((l) => l.unitPricePaise <= 0)
            ? 'Price not found'
            : 'Needs answer',
      VoiceSessionMode.actionResult => 'Done',
      _ => 'Listening...',
    };

    final dialState = switch (session.mode) {
      VoiceSessionMode.tooNoisy ||
      VoiceSessionMode.needsAnswer => VoiceDialState.needsAnswer,
      VoiceSessionMode.thinking => VoiceDialState.thinking,
      VoiceSessionMode.listening => VoiceDialState.listening,
      _ => draft.hasDoubts ? VoiceDialState.needsAnswer : VoiceDialState.idle,
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header: state chip + count + running total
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
                                color: (isNoisy || needsAnswer)
                                    ? TijoriColors.warningSurface
                                    : TijoriColors.surface,
                                borderRadius: TijoriRadius.fullAll,
                                border: Border.all(
                                  color: (isNoisy || needsAnswer)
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
                            const DemoBadge(label: 'Demo'),
                          ],
                        ),
                        const SizedBox(height: TijoriSpacing.xs),
                        Text(
                          draft.lines.isEmpty
                              ? 'New Bill'
                              : 'New Bill · ${draft.lines.length} items',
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

            // Live draft rows + transcript + debug panel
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
                            _buildDraftRow(draft.lines[i]),
                          ],
                        ],
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(TijoriSpacing.lg),
                        child: Text(
                          'Try saying or tapping below:\n"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel"',
                          textAlign: TextAlign.center,
                          style: TijoriText.body(context)
                              .copyWith(color: TijoriColors.muted),
                        ),
                      ),
                    ),

                  const SizedBox(height: TijoriSpacing.md),

                  // Noisy prompt or live transcript above dial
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
                            'Please repeat',
                            style: TijoriText.headlineSm(context),
                          ),
                          const SizedBox(height: TijoriSpacing.xs),
                          Text(
                            session.message.isEmpty
                                ? 'Could not hear the last item clearly'
                                : session.message,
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
                      session.message,
                      textAlign: TextAlign.center,
                      style: TijoriText.labelMd(context).copyWith(
                        color: needsAnswer
                            ? TijoriColors.primary
                            : TijoriColors.success,
                      ),
                    ),
                  ],

                  const VoiceDebugPanel(),
                ],
              ),
            ),

            // Bottom dial + Stop button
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
                    onTap: () => ref
                        .read(voiceSessionControllerProvider.notifier)
                        .startListening(),
                  ),
                  const SizedBox(width: TijoriSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(voiceSessionControllerProvider.notifier)
                            .stopListening();
                        if (draft.lines.isNotEmpty) {
                          context.pushReplacement('/confirm');
                        } else {
                          context.pop();
                        }
                      },
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Stop'),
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

  Widget _buildDraftRow(DraftBillLine line) {
    final doubt = line.doubt;
    if (doubt != null) {
      final buttons = <DoubtChoiceButton>[];
      if (doubt.kind == DoubtKind.quantityOrUnit) {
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
        for (final c in doubt.itemChoices) {
          buttons.add(
            DoubtChoiceButton(
              label: c.name,
              onPressed: () => ref
                  .read(billDraftControllerProvider.notifier)
                  .resolveProductChoice(line.lineId, c),
            ),
          );
        }
      }
      return DoubtfulRow(
        title: '${line.name} · ${formatQuantity(line.baseQuantity, line.unit)}',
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
    );
  }
}

/// Stitch "Listening State — Mic Off".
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
                          'Mic is off',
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
                    const VoiceDial(
                      state: VoiceDialState.micOff,
                      size: 144,
                      showGlow: false,
                    ),
                    const SizedBox(height: TijoriSpacing.lg),
                    Text(
                      'Turn on microphone',
                      style: TijoriText.headline(context),
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      message.isEmpty
                          ? 'Tijori needs microphone permission to create bills by voice.'
                          : message,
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
                label: const Text('Turn on microphone'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              OutlinedButton(
                onPressed: onManual,
                child: const Text('Enter manually'),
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
                    Text('No internet', style: TijoriText.headline(context)),
                    const SizedBox(height: TijoriSpacing.sm),
                    Text(
                      message.isEmpty
                          ? 'Voice needs internet in live mode. You can continue billing manually right now.'
                          : message,
                      textAlign: TextAlign.center,
                      style: TijoriText.body(context)
                          .copyWith(color: TijoriColors.muted),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: onManual,
                child: const Text('Enter bill manually'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Try voice again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
