import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_controller.dart';

/// `[00.2 Shop]` Register Store & Switcher screen.
/// Lets owners create one or more stores (Kirana, Stationery, General, Medical)
/// and switch the active store across the entire app.
class StoreSetupScreen extends ConsumerStatefulWidget {
  const StoreSetupScreen({super.key});

  @override
  ConsumerState<StoreSetupScreen> createState() => _StoreSetupScreenState();
}

class _StoreSetupScreenState extends ConsumerState<StoreSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  String _category = 'kirana';
  bool _seedStarterItems = true;
  bool _saving = false;
  String? _error;

  static const _categories = [
    ('kirana', Icons.storefront_rounded),
    ('stationery', Icons.edit_note_rounded),
    ('general', Icons.shopping_bag_outlined),
    ('medical', Icons.medication_outlined),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _addStore() async {
    if (_saving || _nameCtrl.text.trim().isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(shopRepositoryProvider)
          .createStore(
            name: _nameCtrl.text.trim(),
            category: _category,
            area: _areaCtrl.text.trim(),
            seedStarterItems: _seedStarterItems,
            activate: true,
          );
      _nameCtrl.clear();
      _areaCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stores = ref.watch(storesStreamProvider).value ?? const [];
    final activeStoreId = ref.watch(activeStoreIdProvider);
    Store? activeStore;
    for (final s in stores) {
      if (s.id == activeStoreId) {
        activeStore = s;
        break;
      }
    }
    activeStore ??= stores.isEmpty ? null : stores.first;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(child: Text(l10n.createYourStore)),
                if (stores.isEmpty) ...[
                  const SizedBox(width: TijoriSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: TijoriSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: TijoriColors.warningSurface,
                      borderRadius: TijoriRadius.fullAll,
                      border: Border.all(color: TijoriColors.warningBorder),
                    ),
                    child: Text(
                      'Final step',
                      style: TijoriText.labelSm(context)
                          .copyWith(color: TijoriColors.primary),
                    ),
                  ),
                ],
              ],
            ),
            Text(l10n.addOneOrMoreStores, style: TijoriText.labelSm(context)),
          ],
        ),
        actions: [
          if (stores.isEmpty)
            IconButton(
              tooltip: l10n.signOut,
              icon: const Icon(Icons.logout_rounded),
              onPressed: () async {
                await ref.read(authControllerProvider).signOut();
                if (context.mounted) context.go('/auth');
              },
            ),
        ],
      ),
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
                    TextField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(labelText: l10n.storeName),
                    ),
                    const SizedBox(height: TijoriSpacing.md),
                    Text(l10n.storeType, style: TijoriText.labelMd(context)),
                    const SizedBox(height: TijoriSpacing.sm),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: TijoriSpacing.sm,
                      mainAxisSpacing: TijoriSpacing.sm,
                      childAspectRatio: 2.3,
                      children: [
                        for (final cat in _categories)
                          InkWell(
                            borderRadius: TijoriRadius.mdAll,
                            onTap: () => setState(() => _category = cat.$1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: TijoriSpacing.sm,
                                vertical: TijoriSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: _category == cat.$1
                                    ? TijoriColors.primary
                                    : TijoriColors.neutral,
                                borderRadius: TijoriRadius.mdAll,
                                border: Border.all(
                                  color: _category == cat.$1
                                      ? TijoriColors.primary
                                      : TijoriColors.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    cat.$2,
                                    size: 20,
                                    color: _category == cat.$1
                                        ? TijoriColors.surface
                                        : TijoriColors.primary,
                                  ),
                                  const SizedBox(width: TijoriSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      CatalogLocalizer.storeCategory(
                                        l10n,
                                        cat.$1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TijoriText.labelMd(context)
                                          .copyWith(
                                            color: _category == cat.$1
                                                ? TijoriColors.surface
                                                : TijoriColors.primary,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: TijoriSpacing.md),
                    TextField(
                      controller: _areaCtrl,
                      decoration: InputDecoration(labelText: l10n.areaOrCity),
                    ),
                    const SizedBox(height: TijoriSpacing.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.addStarterItems,
                        style: TijoriText.body(context),
                      ),
                      value: _seedStarterItems,
                      onChanged: (v) => setState(() => _seedStarterItems = v),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: TijoriSpacing.sm),
                      Text(
                        _error!,
                        style: TijoriText.labelMd(context)
                            .copyWith(color: TijoriColors.danger),
                      ),
                    ],
                    const SizedBox(height: TijoriSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _addStore,
                      icon: const Icon(Icons.add_business_outlined),
                      label: Text(l10n.addStoreToList),
                    ),
                  ],
                ),
              ),
            ),

            if (stores.isNotEmpty) ...[
              const SizedBox(height: TijoriSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.yourStoresTapToSelect,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TijoriText.titleMd(context),
                    ),
                  ),
                  Text(
                    l10n.storeCount(stores.length),
                    style: TijoriText.labelSm(context),
                  ),
                ],
              ),
              const SizedBox(height: TijoriSpacing.sm),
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
                          color: stores[i].id == activeStore?.id
                              ? TijoriColors.success
                              : TijoriColors.primary,
                        ),
                        title: Text(
                          CatalogLocalizer.shopName(l10n, stores[i].name),
                          style: TijoriText.titleMd(context),
                        ),
                        subtitle: Text(
                          '${CatalogLocalizer.storeCategory(l10n, stores[i].category)}${stores[i].area == null ? '' : ' · ${stores[i].area}'}',
                          style: TijoriText.labelMd(context),
                        ),
                        trailing: stores[i].id == activeStore?.id
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: TijoriColors.success,
                              )
                            : null,
                        onTap: () => ref
                            .read(shopRepositoryProvider)
                            .setActiveStore(stores[i]),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: TijoriSpacing.md),
              if (activeStore != null)
                ElevatedButton.icon(
                  onPressed: () => context.go('/counter'),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    l10n.openStore(
                      CatalogLocalizer.shopName(l10n, activeStore.name),
                    ),
                  ),
                ),
            ],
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
