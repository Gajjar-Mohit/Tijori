import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/voice/fake_voice_services.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../application/voice_session_controller.dart';

/// Collapsible debug/demo drawer allowing custom typed transcripts or scripted
/// scenarios (noise, unknown item, unclear quantity, offline, mic off, etc.).
class VoiceDebugPanel extends ConsumerStatefulWidget {
  const VoiceDebugPanel({super.key});

  @override
  ConsumerState<VoiceDebugPanel> createState() => _VoiceDebugPanelState();
}

class _VoiceDebugPanelState extends ConsumerState<VoiceDebugPanel> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    await ref
        .read(voiceSessionControllerProvider.notifier)
        .submitTypedTranscript(text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: TijoriSpacing.sm),
      decoration: BoxDecoration(
        color: TijoriColors.surface,
        borderRadius: TijoriRadius.mdAll,
        border: Border.all(color: TijoriColors.hairline),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: TijoriSpacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(
          TijoriSpacing.md,
          0,
          TijoriSpacing.md,
          TijoriSpacing.md,
        ),
        title: Row(
          children: [
            const DemoBadge(label: 'Demo'),
            const SizedBox(width: TijoriSpacing.sm),
            Expanded(
              child: Text(
                'Simulated voice input',
                style: TijoriText.labelMd(context)
                    .copyWith(color: TijoriColors.primary),
              ),
            ),
          ],
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    hintText: 'Type transcript (e.g. 2 kilo aata)',
                  ),
                ),
              ),
              const SizedBox(width: TijoriSpacing.sm),
              ElevatedButton(onPressed: _submit, child: const Text('Send')),
            ],
          ),
          const SizedBox(height: TijoriSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: TijoriSpacing.sm,
              runSpacing: TijoriSpacing.sm,
              children: [
                for (final scenario in kFakeVoiceScenarios)
                  ActionChip(
                    label: Text(
                      scenario.label,
                      style: TijoriText.labelSm(context)
                          .copyWith(color: TijoriColors.primary),
                    ),
                    backgroundColor: TijoriColors.neutral,
                    side: const BorderSide(color: TijoriColors.border),
                    onPressed: () => ref
                        .read(voiceSessionControllerProvider.notifier)
                        .runScenario(scenario),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
