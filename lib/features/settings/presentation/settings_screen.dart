import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/demo_badge.dart';

/// Settings screen: shop name, language, demo mode info, reset seed data,
/// and quick links to simulated voice error states & first-run setup.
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

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsStreamProvider).value;
    if (settings != null && !_loaded) {
      _shopCtrl.text = settings.shopName;
      _loaded = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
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
                    Text('Shop details', style: TijoriText.titleMd(context)),
                    const SizedBox(height: TijoriSpacing.sm),
                    TextField(
                      controller: _shopCtrl,
                      decoration: const InputDecoration(labelText: 'Shop name'),
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    ElevatedButton(
                      onPressed: () async {
                        await ref
                            .read(shopRepositoryProvider)
                            .updateSettings(shopName: _shopCtrl.text);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Shop name saved.')),
                          );
                        }
                      },
                      child: const Text('Save shop name'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // Language picker
            Card(
              child: Padding(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Language', style: TijoriText.titleMd(context)),
                    const SizedBox(height: TijoriSpacing.sm),
                    Wrap(
                      spacing: TijoriSpacing.sm,
                      children: [
                        for (final entry in const [
                          ('en', 'English'),
                          ('hi', 'हिन्दी'),
                          ('gu', 'ગુજરાતી'),
                        ])
                          ChoiceChip(
                            label: Text(entry.$2),
                            selected:
                                (settings?.languageCode ?? 'en') == entry.$1,
                            selectedColor: TijoriColors.primary,
                            labelStyle: TijoriText.labelMd(context).copyWith(
                              color:
                                  (settings?.languageCode ?? 'en') == entry.$1
                                  ? TijoriColors.surface
                                  : TijoriColors.primary,
                            ),
                            onSelected: (_) => ref
                                .read(shopRepositoryProvider)
                                .updateSettings(languageCode: entry.$1),
                          ),
                      ],
                    ),
                  ],
                ),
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
                          'Voice & Demo tools',
                          style: TijoriText.titleMd(context),
                        ),
                        const DemoBadge(label: 'Demo'),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.hearing_rounded),
                    title: const Text('Test: Too noisy'),
                    onTap: () => context.push('/listening?mode=too_noisy'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.sell_outlined),
                    title: const Text('Test: Ask missing price'),
                    onTap: () => context.push('/listening?mode=unknown_item'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.wifi_off_rounded),
                    title: const Text('Test: No internet'),
                    onTap: () => context.push('/listening?mode=offline'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.mic_off_rounded),
                    title: const Text('Test: Mic permission denied'),
                    onTap: () => context.push('/listening?mode=mic_off'),
                  ),
                  const Divider(height: 1, color: TijoriColors.hairline),
                  ListTile(
                    leading: const Icon(Icons.restart_alt_rounded),
                    title: const Text('Open First Run setup'),
                    onTap: () => context.push('/first-run'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // Reset demo data
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: TijoriColors.danger,
                side: const BorderSide(color: TijoriColors.dangerBorder),
              ),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Reset demo data?'),
                    content: const Text(
                      'This restores the default Shree Ganesh Kirana seed products, customers, bills, and expenses.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: TijoriColors.danger,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref
                      .read(shopRepositoryProvider)
                      .resetDemoData(markOnboardingDone: true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo data reset.')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Reset demo data'),
            ),
          ],
        ),
      ),
    );
  }
}
