import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/supported_languages.dart';
import '../../../data/sarvam/sarvam_key_storage.dart';
import '../../../data/sync/backup_export.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../onboarding/application/auth_controller.dart';

/// Settings screen: shop name, full Indian language selector (saved in Drift),
/// voice simulation tools, and demo data reset.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _shopCtrl = TextEditingController();
  final _sarvamKeyCtrl = TextEditingController();
  bool _loaded = false;
  bool _syncing = false;
  bool _obscureSarvam = true;

  @override
  void dispose() {
    _shopCtrl.dispose();
    _sarvamKeyCtrl.dispose();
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
                        final newName = _shopCtrl.text.trim();
                        if (newName.isEmpty) return;
                        final repo = ref.read(shopRepositoryProvider);
                        final activeStoreId = ref.read(activeStoreIdProvider);
                        if (activeStoreId.isNotEmpty) {
                          await repo.updateStore(
                            storeId: activeStoreId,
                            name: newName,
                          );
                        } else {
                          await repo.updateSettings(shopName: newName);
                        }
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

            // Sarvam AI API Key (stored strictly in secure storage)
            _buildSarvamCard(context),
            const SizedBox(height: TijoriSpacing.md),

            // Cloud sync & local backup export
            _buildSyncAndBackupCard(context, settings),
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
            if (settings?.demoMode ?? true) ...[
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
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.demoDataReset)),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.delete_sweep_outlined),
                label: Text(l10n.resetDemoData),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSarvamCard(BuildContext context) {
    final savedKey = ref.watch(sarvamApiKeyProvider);
    final configured = savedKey != null && savedKey.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TijoriSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sarvam AI (Saaras v4)',
                  style: TijoriText.titleMd(context),
                ),
                Text(
                  configured ? 'Active' : 'Demo mode',
                  style: TijoriText.labelSm(context).copyWith(
                    color: configured
                        ? TijoriColors.success
                        : TijoriColors.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: TijoriSpacing.xs),
            Text(
              'Stored only in secure device storage. Never logged, synced, or committed.',
              style: TijoriText.labelSm(context),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            TextField(
              controller: _sarvamKeyCtrl,
              obscureText: _obscureSarvam,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: configured
                    ? 'Replace Sarvam API key'
                    : 'Sarvam API subscription key',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureSarvam
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _obscureSarvam = !_obscureSarvam),
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final key = _sarvamKeyCtrl.text.trim();
                      if (key.isEmpty) return;
                      await ref.read(sarvamApiKeyProvider.notifier).save(key);
                      _sarvamKeyCtrl.clear();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sarvam key saved securely'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.key_rounded, size: 18),
                    label: const Text('Save key'),
                  ),
                ),
                if (configured) ...[
                  const SizedBox(width: TijoriSpacing.sm),
                  OutlinedButton(
                    onPressed: () async {
                      await ref.read(sarvamApiKeyProvider.notifier).clear();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sarvam key cleared')),
                      );
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncAndBackupCard(BuildContext context, dynamic settings) {
    final pendingCount = ref.watch(pendingOutboxCountProvider).value ?? 0;
    final auth = ref.watch(authControllerProvider);
    final lastSync = settings?.lastSyncAt as DateTime?;
    final lastErr = settings?.lastSyncError as String?;
    final syncLabel = lastSync == null
        ? 'Not synced yet'
        : 'Last synced ${DateFormat.MMMd().add_jm().format(lastSync.toLocal())}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TijoriSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Cloud backup & sync', style: TijoriText.titleMd(context)),
                Text(
                  pendingCount == 0 ? 'All synced' : '$pendingCount pending',
                  style: TijoriText.labelSm(context).copyWith(
                    color: pendingCount == 0
                        ? TijoriColors.success
                        : TijoriColors.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: TijoriSpacing.xs),
            Text(
              auth.isCloudConfigured && auth.currentUser != null
                  ? syncLabel
                  : 'Offline mode · Sign in with email to enable cloud backup',
              style: TijoriText.labelMd(context),
            ),
            if (lastErr != null && lastErr.isNotEmpty) ...[
              const SizedBox(height: TijoriSpacing.xs),
              Text(
                lastErr,
                style: TijoriText.labelSm(context)
                    .copyWith(color: TijoriColors.danger),
              ),
            ],
            const SizedBox(height: TijoriSpacing.sm),
            ElevatedButton.icon(
              onPressed: (_syncing || !auth.isCloudConfigured)
                  ? null
                  : () async {
                      setState(() => _syncing = true);
                      try {
                        final res = await ref
                            .read(syncServiceProvider)
                            .syncNow();
                        if (!context.mounted) return;
                        final msg = res.skipped
                            ? 'Sign in first to sync'
                            : (res.ok
                                  ? 'Synced (${res.pushedCount} up, ${res.pulledCount} down)'
                                  : (res.errorMessage ?? 'Sync paused'));
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(msg)));
                      } finally {
                        if (mounted) setState(() => _syncing = false);
                      }
                    },
              icon: const Icon(Icons.sync_rounded),
              label: Text(_syncing ? 'Syncing...' : 'Sync now'),
            ),
            const SizedBox(height: TijoriSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => BackupExporter.shareJsonBackup(
                      ref.read(appDatabaseProvider),
                    ),
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('JSON backup'),
                  ),
                ),
                const SizedBox(width: TijoriSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => BackupExporter.shareBillsCsv(
                      ref.read(appDatabaseProvider),
                    ),
                    icon: const Icon(Icons.table_chart_outlined, size: 18),
                    label: const Text('Bills CSV'),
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
