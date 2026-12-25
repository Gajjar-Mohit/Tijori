import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/supported_languages.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';

/// Settings screen: shop name, full Indian language selector (saved in Drift),
/// voice simulation tools, and demo data reset.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _shopCtrl = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _shopCtrl.dispose();
    super.dispose();
  }

  Future<void> _showLanguageSheet(
    BuildContext context,
    AppLocalizations l10n,
    String currentCode,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (ctx, scrollCtrl) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.chooseYourLanguage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TijoriText.headlineSm(ctx),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: TijoriColors.hairline),
              Expanded(
                child: ListView.separated(
                  controller: scrollCtrl,
                  itemCount: kSupportedLanguages.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: TijoriColors.hairline),
                  itemBuilder: (ctx, i) {
                    final lang = kSupportedLanguages[i];
                    final selected = lang.code == currentCode;
                    return ListTile(
                      minTileHeight: TijoriSpacing.minTouch,
                      title: Text(
                        lang.nativeName,
                        style: TijoriText.titleMd(ctx),
                      ),
                      subtitle: Text(
                        lang.englishName,
                        style: TijoriText.labelMd(ctx),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: TijoriColors.success,
                            )
                          : null,
                      onTap: () async {
                        await ref
                            .read(shopRepositoryProvider)
                            .updateSettings(languageCode: lang.code);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsStreamProvider).value;
    final currentCode = settings?.languageCode ?? 'en';
    final currentLang = languageForCode(currentCode);

    if (settings != null && !_loaded) {
      _shopCtrl.text = settings.shopName;
      _loaded = true;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.shopDetails, style: TijoriText.titleMd(context)),
                    const SizedBox(height: TijoriSpacing.sm),
                    TextField(
                      controller: _shopCtrl,
                      decoration: InputDecoration(labelText: l10n.shopName),
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    ElevatedButton(
                      onPressed: () async {
                        await ref
                            .read(shopRepositoryProvider)
                            .updateSettings(shopName: _shopCtrl.text);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.shopNameSaved)),
                          );
                        }
                      },
                      child: Text(l10n.saveShopName),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // Full offline Indian language selector (persisted in SQLite)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                minTileHeight: TijoriSpacing.minTouch,
                leading: const Icon(
                  Icons.translate_rounded,
                  color: TijoriColors.primary,
                ),
                title: Text(l10n.language, style: TijoriText.titleMd(context)),
                subtitle: Text(
                  '${currentLang.nativeName} · ${currentLang.englishName}',
                  style: TijoriText.labelMd(context),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showLanguageSheet(context, l10n, currentCode),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // Voice & photo simulation states (Part 1 Demo)
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      TijoriSpacing.md,
                      TijoriSpacing.md,
                      TijoriSpacing.md,
                      TijoriSpacing.xs,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.voiceDemoTools,
                          style: TijoriText.titleMd(context),
                        ),
                        DemoBadge(label: l10n.demo),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.hearing_rounded),
                    title: Text(l10n.testTooNoisy),
                    onTap: () => context.push('/listening?mode=too_noisy'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.sell_outlined),
                    title: Text(l10n.testAskMissingPrice),
                    onTap: () => context.push('/listening?mode=unknown_item'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.wifi_off_rounded),
                    title: Text(l10n.testNoInternet),
                    onTap: () => context.push('/listening?mode=offline'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.mic_off_rounded),
                    title: Text(l10n.testMicDenied),
                    onTap: () => context.push('/listening?mode=mic_off'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.restart_alt_rounded),
                    title: Text(l10n.openFirstRunSetup),
                    onTap: () => context.push('/first-run'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: TijoriColors.danger,
                side: const BorderSide(color: TijoriColors.dangerBorder),
              ),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('${l10n.resetDemoData}?'),
                    content: Text(l10n.resetDemoDataBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(l10n.cancel),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: TijoriColors.danger,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l10n.reset),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref
                      .read(shopRepositoryProvider)
                      .resetDemoData(markOnboardingDone: true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(l10n.demoDataReset)));
                  }
                }
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(l10n.resetDemoData),
            ),
          ],
        ),
      ),
    );
  }
}
