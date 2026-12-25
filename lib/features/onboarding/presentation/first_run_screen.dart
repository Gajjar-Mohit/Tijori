import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/supported_languages.dart';
import '../../../core/voice/voice_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../../shared/widgets/tijori_logo.dart';
import '../../../shared/widgets/voice_dial.dart';

/// First-run onboarding matching Stitch "First Run — Setup".
class FirstRunScreen extends ConsumerStatefulWidget {
  const FirstRunScreen({super.key});

  @override
  ConsumerState<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends ConsumerState<FirstRunScreen> {
  final _shopCtrl = TextEditingController(text: 'Shree Ganesh Kirana');
  bool _practicing = false;

  @override
  void dispose() {
    _shopCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectLanguage(String code) async {
    await ref.read(shopRepositoryProvider).updateSettings(languageCode: code);
  }

  Future<void> _finish() async {
    await ref
        .read(shopRepositoryProvider)
        .updateSettings(
          shopName: _shopCtrl.text.trim().isEmpty
              ? 'Shree Ganesh Kirana'
              : _shopCtrl.text.trim(),
          onboardingDone: true,
        );
    if (mounted) context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLang =
        ref.watch(settingsStreamProvider).value?.languageCode ?? 'en';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: TijoriSpacing.sm),
                child: Center(child: TijoriLogo(size: 44, showWordmark: true)),
              ),
              const SizedBox(height: TijoriSpacing.md),

              // 1. Choose language (all 13 languages, live preview & persisted)
              Text(
                l10n.chooseYourLanguage,
                style: TijoriText.headlineSm(context),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              SizedBox(
                height: TijoriSpacing.minTouch,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kSupportedLanguages.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: TijoriSpacing.sm),
                  itemBuilder: (context, index) {
                    final lang = kSupportedLanguages[index];
                    final selected = currentLang == lang.code;
                    return ChoiceChip(
                      label: Text(lang.nativeName),
                      selected: selected,
                      selectedColor: TijoriColors.primary,
                      backgroundColor: TijoriColors.surface,
                      side: BorderSide(
                        color: selected
                            ? TijoriColors.primary
                            : TijoriColors.hairline,
                      ),
                      labelStyle: TijoriText.labelMd(context).copyWith(
                        color: selected
                            ? TijoriColors.surface
                            : TijoriColors.primary,
                      ),
                      onSelected: (_) => _selectLanguage(lang.code),
                    );
                  },
                ),
              ),
              const SizedBox(height: TijoriSpacing.lg),

              // 2. Shop name
              Text(l10n.speakYourShopName, style: TijoriText.titleMd(context)),
              const SizedBox(height: TijoriSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TijoriSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _shopCtrl,
                          style: TijoriText.headlineSm(context),
                          decoration: InputDecoration(
                            labelText: l10n.heardShopName,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      const SizedBox(width: TijoriSpacing.sm),
                      IconButton.filled(
                        tooltip: l10n.simulatedVoiceInput,
                        style: IconButton.styleFrom(
                          backgroundColor: TijoriColors.primary,
                          minimumSize: const Size(
                            TijoriSpacing.minTouch,
                            TijoriSpacing.minTouch,
                          ),
                        ),
                        onPressed: () {
                          setState(() => _shopCtrl.text = l10n.demoShopName);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${l10n.demo}: "${l10n.demoShopName}"',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.mic_rounded),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: TijoriSpacing.lg),

              // 3. Practice first bill
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(TijoriSpacing.md),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (ref.watch(speechToTextProvider).isDemo) ...[
                          DemoBadge(label: l10n.demoTrial),
                          const SizedBox(height: TijoriSpacing.md),
                        ],
                        Text(
                          l10n.speakYourFirstBill,
                          style: TijoriText.headline(context),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        Text(
                          l10n.firstBillExample,
                          style: TijoriText.body(context)
                              .copyWith(color: TijoriColors.muted),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: TijoriSpacing.md),
                        VoiceDial(
                          state: _practicing
                              ? VoiceDialState.listening
                              : VoiceDialState.idle,
                          size: TijoriSpacing.dialMedium,
                          semanticLabel: l10n.speakYourFirstBill,
                          onTap: () {
                            setState(() => _practicing = !_practicing);
                            context.push('/listening?mode=full_bill');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: TijoriSpacing.md),

              ElevatedButton.icon(
                onPressed: _finish,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(l10n.getStarted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
