import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/l10n/supported_languages.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/application/auth_controller.dart';

/// `[05 Tab]` Profile — Account, multi-store switcher, app language, settings,
/// and sign out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsStreamProvider).value;
    final stores = ref.watch(storesStreamProvider).value ?? const [];
    final activeStoreId = ref.watch(activeStoreIdProvider);
    final currentLang = settings?.languageCode ?? 'en';
    final pendingCount = ref.watch(pendingOutboxCountProvider).value ?? 0;
    final auth = ref.watch(authControllerProvider);
    final cloudSignedIn = auth.isCloudConfigured && auth.currentUser != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            // Owner card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(TijoriSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: TijoriColors.neutral,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: TijoriColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: TijoriSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings?.ownerName ?? 'Rameshbhai Patel',
                            style: TijoriText.titleMd(context),
                          ),
                          Text(
                            settings?.ownerEmail ??
                                settings?.ownerPhone ??
                                'Offline demo account',
                            style: TijoriText.labelMd(context),
                          ),
                          const SizedBox(height: TijoriSpacing.xs),
                          Row(
                            children: [
                              Icon(
                                cloudSignedIn
                                    ? (pendingCount == 0
                                          ? Icons.cloud_done_outlined
                                          : Icons.cloud_upload_outlined)
                                    : Icons.cloud_off_outlined,
                                size: 15,
                                color: cloudSignedIn
                                    ? (pendingCount == 0
                                          ? TijoriColors.success
                                          : TijoriColors.tertiary)
                                    : TijoriColors.muted,
                              ),
                              const SizedBox(width: TijoriSpacing.xs),
                              Text(
                                cloudSignedIn
                                    ? (pendingCount == 0
                                          ? 'Cloud synced'
                                          : '$pendingCount pending sync')
                                    : 'Offline mode',
                                style: TijoriText.labelSm(context).copyWith(
                                  color: cloudSignedIn
                                      ? (pendingCount == 0
                                            ? TijoriColors.success
                                            : TijoriColors.tertiary)
                                      : TijoriColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (cloudSignedIn)
                      IconButton(
                        tooltip: 'Sync now',
                        icon: const Icon(Icons.sync_rounded),
                        onPressed: () async {
                          final res = await ref
                              .read(syncServiceProvider)
                              .syncNow();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                res.ok
                                    ? 'Synced (${res.pushedCount} up, ${res.pulledCount} down)'
                                    : (res.errorMessage ?? 'Sync paused'),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // My Stores switcher
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.myStores, style: TijoriText.titleMd(context)),
                TextButton.icon(
                  onPressed: () => context.push('/store-setup'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.addStore),
                ),
              ],
            ),
            const SizedBox(height: TijoriSpacing.xs),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < stores.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: TijoriColors.hairline),
                    ListTile(
                      minTileHeight: TijoriSpacing.minTouch,
                      leading: Icon(
                        _iconForCategory(stores[i].category),
                        color: stores[i].id == activeStoreId
                            ? TijoriColors.success
                            : TijoriColors.primary,
                      ),
                      title: Text(
                        CatalogLocalizer.shopName(l10n, stores[i].name),
                        style: TijoriText.titleMd(context),
                      ),
                      subtitle: Text(
                        CatalogLocalizer.storeCategory(
                          l10n,
                          stores[i].category,
                        ),
                        style: TijoriText.labelMd(context),
                      ),
                      trailing: stores[i].id == activeStoreId
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: TijoriSpacing.sm,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: TijoriColors.successSoft,
                                borderRadius: TijoriRadius.fullAll,
                              ),
                              child: Text(
                                l10n.active,
                                style: TijoriText.labelSm(context)
                                    .copyWith(color: TijoriColors.success),
                              ),
                            )
                          : null,
                      onTap: () async {
                        await ref
                            .read(shopRepositoryProvider)
                            .setActiveStore(stores[i]);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: TijoriSpacing.md),

            // Quick language switcher (all 13 languages persisted in SQLite)
            Text(l10n.appLanguage, style: TijoriText.titleMd(context)),
            const SizedBox(height: TijoriSpacing.sm),
            SizedBox(
              height: TijoriSpacing.minTouch,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kSupportedLanguages.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: TijoriSpacing.sm),
                itemBuilder: (ctx, i) {
                  final lang = kSupportedLanguages[i];
                  final selected = lang.code == currentLang;
                  return ChoiceChip(
                    label: Text(lang.nativeName),
                    selected: selected,
                    selectedColor: TijoriColors.primary,
                    backgroundColor: TijoriColors.surface,
                    labelStyle: TijoriText.labelMd(ctx).copyWith(
                      color: selected
                          ? TijoriColors.surface
                          : TijoriColors.primary,
                    ),
                    onSelected: (_) => ref
                        .read(shopRepositoryProvider)
                        .updateSettings(languageCode: lang.code),
                  );
                },
              ),
            ),
            const SizedBox(height: TijoriSpacing.lg),

            OutlinedButton.icon(
              onPressed: () async {
                if (cloudSignedIn && pendingCount > 0) {
                  final choice = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('$pendingCount unsynced changes'),
                      content: const Text(
                        'Signing out clears local data from this phone. Sync first so your latest bills are backed up.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, 'cancel'),
                          child: Text(l10n.cancel),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: TijoriColors.danger,
                          ),
                          onPressed: () => Navigator.pop(ctx, 'force'),
                          child: const Text('Sign out anyway'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, 'sync'),
                          child: const Text('Sync & sign out'),
                        ),
                      ],
                    ),
                  );
                  if (choice == 'cancel' || choice == null) return;
                  if (choice == 'sync') {
                    final res = await ref.read(syncServiceProvider).syncNow();
                    if (!res.ok) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            res.errorMessage ??
                                'Sync failed; staying signed in.',
                          ),
                        ),
                      );
                      return;
                    }
                  }
                }
                await ref.read(authControllerProvider).signOut();
                if (context.mounted) context.go('/auth');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: TijoriColors.danger,
                side: const BorderSide(color: TijoriColors.dangerBorder),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.signOut),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(String category) => switch (category) {
    'stationery' => Icons.edit_note_rounded,
    'general' => Icons.shopping_bag_outlined,
    'medical' => Icons.medication_outlined,
    _ => Icons.storefront_rounded,
  };
}
