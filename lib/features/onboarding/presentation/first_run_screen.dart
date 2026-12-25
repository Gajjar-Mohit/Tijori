import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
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
  String _lang = 'hi';
  bool _practicing = false;

  @override
  void dispose() {
    _shopCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref
        .read(shopRepositoryProvider)
        .updateSettings(
          shopName: _shopCtrl.text.trim().isEmpty
              ? 'Shree Ganesh Kirana'
              : _shopCtrl.text.trim(),
          languageCode: _lang,
          onboardingDone: true,
        );
    if (mounted) context.go('/counter');
  }

  @override
  Widget build(BuildContext context) {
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

              // 1. Choose language
              Text(
                'Choose your language',
                style: TijoriText.headlineSm(context),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              Container(
                padding: const EdgeInsets.all(TijoriSpacing.sm),
                decoration: BoxDecoration(
                  color: TijoriColors.surface,
                  borderRadius: TijoriRadius.mdAll,
                  border: Border.all(color: TijoriColors.hairline),
                ),
                child: Row(
                  children: [
                    _LangTab(
                      label: 'हिन्दी',
                      selected: _lang == 'hi',
                      onTap: () => setState(() => _lang = 'hi'),
                    ),
                    const SizedBox(width: TijoriSpacing.sm),
                    _LangTab(
                      label: 'ગુજરાતી',
                      selected: _lang == 'gu',
                      onTap: () => setState(() => _lang = 'gu'),
                    ),
                    const SizedBox(width: TijoriSpacing.sm),
                    _LangTab(
                      label: 'English',
                      selected: _lang == 'en',
                      onTap: () => setState(() => _lang = 'en'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TijoriSpacing.lg),

              // 2. Shop name
              Text('Speak your shop name', style: TijoriText.titleMd(context)),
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
                          decoration: const InputDecoration(
                            labelText: 'Heard shop name',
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
                        tooltip: 'Simulate voice shop name (Demo)',
                        style: IconButton.styleFrom(
                          backgroundColor: TijoriColors.primary,
                          minimumSize: const Size(
                            TijoriSpacing.minTouch,
                            TijoriSpacing.minTouch,
                          ),
                        ),
                        onPressed: () {
                          setState(
                            () => _shopCtrl.text = 'Shree Ganesh Kirana',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Demo voice: "Shree Ganesh Kirana"',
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
                        const DemoBadge(label: 'Trial · Demo'),
                        const SizedBox(height: TijoriSpacing.md),
                        Text(
                          'Speak your first bill',
                          style: TijoriText.headline(context),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        Text(
                          'Example: "2 kilo aata, 1 litre tel"',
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
                label: const Text('Get started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangTab extends StatelessWidget {
  const _LangTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: TijoriSpacing.minTouch,
        child: Material(
          color: selected ? TijoriColors.primary : Colors.transparent,
          borderRadius: TijoriRadius.smAll,
          child: InkWell(
            borderRadius: TijoriRadius.smAll,
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: TijoriText.labelMd(context).copyWith(
                  color: selected ? TijoriColors.surface : TijoriColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
