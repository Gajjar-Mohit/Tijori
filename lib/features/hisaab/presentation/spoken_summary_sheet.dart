import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/hisaab/day_report.dart';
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

  final speaker = ref.read(summarySpeakerProvider);
  final script = buildSummaryScript(report, language);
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
              Flexible(child: SingleChildScrollView(child: Text(widget.script))),
              if (_error != null) ...[
                const SizedBox(height: TijoriSpacing.sm),
                Text(_error!, style: TijoriText.labelMd(context)),
              ],
              if (widget.speaker != null) ...[
                const SizedBox(height: TijoriSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _play,
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(_loading ? '...' : l10n.listen),
                      ),
                    ),
                    const SizedBox(width: TijoriSpacing.sm),
                    IconButton.outlined(
                      onPressed: widget.speaker!.stop,
                      icon: const Icon(Icons.stop_rounded),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
