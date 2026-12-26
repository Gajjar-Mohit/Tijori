import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/supported_languages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/tijori_logo.dart';
import '../../../shared/widgets/voice_dial.dart';

/// 3-slide post-install onboarding carousel matching Stitch v2:
/// Slide 1: Speak, don't type your bills (`01 of 03`) + live 13-language picker
/// Slide 2: Stock & Khata, always sorted (`02 of 03`)
/// Slide 3: Run all your stores together (`03 of 03`)
class FirstRunScreen extends ConsumerStatefulWidget {
  const FirstRunScreen({super.key});

  @override
  ConsumerState<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends ConsumerState<FirstRunScreen> {
  final _pageCtrl = PageController();
  int _index = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectLanguage(String code) async {
    await ref.read(shopRepositoryProvider).updateSettings(languageCode: code);
  }

  Future<void> _goTo(int page) async {
    if (page < 0 || page > 2) return;
    await _pageCtrl.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await ref
          .read(shopRepositoryProvider)
          .updateSettings(onboardingDone: true);
      if (mounted) context.go('/auth');
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLang =
        ref.watch(settingsStreamProvider).value?.languageCode ?? 'en';
    final isLast = _index == 2;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            TijoriSpacing.md,
            TijoriSpacing.sm,
            TijoriSpacing.md,
            TijoriSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar: Back (slides 2-3) or Logo (slide 1) + Skip
              SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_index > 0)
                      IconButton.outlined(
                        onPressed: () => _goTo(_index - 1),
                        icon: const Icon(Icons.arrow_back_rounded),
                      )
                    else
                      const TijoriLogo(size: 32, showWordmark: true),
                    TextButton(
                      onPressed: _finishing ? null : _finish,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TijoriSpacing.sm),

              Expanded(
                child: PageView(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    _OnboardingSlide(
                      step: '01 of 03',
                      title: "Speak, don't type your bills",
                      subtitle: 'Talk naturally while serving customers. Tijori turns your voice into a clean bill in seconds.',
                      visual: _VoiceHeroCard(),
                      extra: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.chooseYourLanguage,
                            style: TijoriText.labelMd(context),
                          ),
                          const SizedBox(height: TijoriSpacing.xs),
                          SizedBox(
                            height: 42,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: kSupportedLanguages.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: TijoriSpacing.xs),
                              itemBuilder: (context, i) {
                                final lang = kSupportedLanguages[i];
                                final selected = currentLang == lang.code;
                                return ChoiceChip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(lang.nativeName),
                                  selected: selected,
                                  selectedColor: TijoriColors.primary,
                                  backgroundColor: TijoriColors.surface,
                                  side: BorderSide(
                                    color: selected
                                        ? TijoriColors.primary
                                        : TijoriColors.hairline,
                                  ),
                                  labelStyle: TijoriText.labelSm(context)
                                      .copyWith(
                                        color: selected
                                            ? TijoriColors.surface
                                            : TijoriColors.primary,
                                      ),
                                  onSelected: (_) => _selectLanguage(lang.code),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const _OnboardingSlide(
                      step: '02 of 03',
                      title: 'Stock & Khata, always sorted',
                      subtitle: 'Get low-stock alerts early and track customer credit without juggling paper notebooks.',
                      visual: _StockKhataHeroCard(),
                    ),
                    const _OnboardingSlide(
                      step: '03 of 03',
                      title: 'Run all your stores together',
                      subtitle: 'Manage Kirana, Stationery, or multiple shops from one phone and switch in a tap.',
                      visual: _MultiStoreHeroCard(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: TijoriSpacing.md),

              // Bottom pagination dots + Next / Get started CTA
              Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    GestureDetector(
                      onTap: () => _goTo(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: _index == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _index == i
                              ? TijoriColors.primary
                              : TijoriColors.border,
                          borderRadius: TijoriRadius.fullAll,
                        ),
                      ),
                    ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _finishing
                        ? null
                        : (isLast ? _finish : () => _goTo(_index + 1)),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(isLast ? l10n.getStarted : 'Next'),
                  ),
                ],
              ),
              const SizedBox(height: TijoriSpacing.sm),
              Text(
                'Built for Indian shopkeepers · 13 Indian languages',
                textAlign: TextAlign.center,
                style: TijoriText.labelSm(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.visual,
    this.extra,
  });

  final String step;
  final String title;
  final String subtitle;
  final Widget visual;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: Center(child: visual)),
        const SizedBox(height: TijoriSpacing.md),
        if (extra != null) ...[
          extra!,
          const SizedBox(height: TijoriSpacing.md),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TijoriSpacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: TijoriColors.neutral,
              borderRadius: TijoriRadius.fullAll,
              border: Border.all(color: TijoriColors.hairline),
            ),
            child: Text(step, style: TijoriText.labelSm(context)),
          ),
        ),
        const SizedBox(height: TijoriSpacing.sm),
        Text(title, style: TijoriText.headline(context)),
        const SizedBox(height: TijoriSpacing.xs),
        Text(
          subtitle,
          style: TijoriText.body(context).copyWith(color: TijoriColors.muted),
        ),
      ],
    );
  }
}

class _VoiceHeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TijoriSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const VoiceDial(
              state: VoiceDialState.idle,
              size: 112,
              showGlow: true,
            ),
            const SizedBox(height: TijoriSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: TijoriSpacing.md,
                vertical: TijoriSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: TijoriColors.neutral,
                borderRadius: TijoriRadius.mdAll,
                border: Border.all(color: TijoriColors.hairline),
              ),
              child: Text(
                '"2 kg aata, 1 litre tel, 500 g dal"',
                textAlign: TextAlign.center,
                style: TijoriText.labelMd(context)
                    .copyWith(color: TijoriColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockKhataHeroCard extends StatelessWidget {
  const _StockKhataHeroCard();

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, Color color, String title, String value) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: TijoriSpacing.xs),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: TijoriRadius.smAll,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: TijoriSpacing.sm),
              Expanded(child: Text(title, style: TijoriText.titleMd(context))),
              Text(
                value,
                style: TijoriText.labelMd(context).copyWith(color: color),
              ),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TijoriSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(
              Icons.inventory_2_outlined,
              TijoriColors.tertiary,
              'Low stock alerts',
              'Early',
            ),
            const Divider(color: TijoriColors.hairline),
            row(
              Icons.document_scanner_outlined,
              TijoriColors.secondary,
              'Scan supplier bills',
              'Fast',
            ),
            const Divider(color: TijoriColors.hairline),
            row(
              Icons.menu_book_rounded,
              TijoriColors.success,
              'Digital khata',
              'Sorted',
            ),
          ],
        ),
      ),
    );
  }
}

class _MultiStoreHeroCard extends StatelessWidget {
  const _MultiStoreHeroCard();

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, String tag, bool selected) =>
        Container(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          decoration: BoxDecoration(
            color: selected ? TijoriColors.primary : TijoriColors.neutral,
            borderRadius: TijoriRadius.mdAll,
            border: Border.all(
              color: selected ? TijoriColors.primary : TijoriColors.hairline,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? TijoriColors.surface : TijoriColors.primary,
              ),
              const SizedBox(width: TijoriSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TijoriText.titleMd(context).copyWith(
                        color: selected
                            ? TijoriColors.surface
                            : TijoriColors.primary,
                      ),
                    ),
                    Text(
                      tag,
                      style: TijoriText.labelSm(context).copyWith(
                        color: selected
                            ? TijoriColors.surface.withValues(alpha: 0.78)
                            : TijoriColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: TijoriColors.surface,
                  size: 20,
                ),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TijoriSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            tile(
              Icons.storefront_rounded,
              'Kirana Store',
              'Active store',
              true,
            ),
            const SizedBox(height: TijoriSpacing.sm),
            tile(
              Icons.edit_note_rounded,
              'Stationery Shop',
              'Switch in one tap',
              false,
            ),
            const SizedBox(height: TijoriSpacing.sm),
            tile(
              Icons.medication_outlined,
              'General & Medical',
              'Separate bills & stock',
              false,
            ),
          ],
        ),
      ),
    );
  }
}
