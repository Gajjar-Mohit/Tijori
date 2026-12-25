import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/l10n/catalog_localizer.dart';
import '../../../core/money/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../../shared/widgets/tijori_logo.dart';
import '../../../shared/widgets/voice_dial.dart';
import '../application/bill_draft_controller.dart';

/// Home screen matching Stitch "Counter — Shree Ganesh Kirana".
class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsStreamProvider).value;
    final hisaabAsync = ref.watch(dailyHisaabProvider);
    final draft = ref.watch(billDraftControllerProvider);
    final rawShopName = settings?.shopName ?? 'Shree Ganesh Kirana';
    final shopName = CatalogLocalizer.shopName(l10n, rawShopName);
    final todaySalesPaise = hisaabAsync.value?.totalSalesPaise ?? 0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top brand strip
              Row(
                children: [
                  const TijoriLogo(size: 36),
                  const SizedBox(width: TijoriSpacing.sm),
                  Expanded(
                    child: Text(
                      shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TijoriText.headlineSm(context),
                    ),
                  ),
                  if (settings?.demoMode ?? true) ...[
                    DemoBadge(label: l10n.demo),
                    const SizedBox(width: TijoriSpacing.xs),
                  ],
                  IconButton(
                    tooltip: l10n.navHisaab,
                    icon: const Icon(Icons.receipt_long_outlined),
                    onPressed: () => context.go('/hisaab'),
                  ),
                ],
              ),
              const SizedBox(height: TijoriSpacing.md),

              // Today's sales card
              InkWell(
                borderRadius: TijoriRadius.mdAll,
                onTap: () => context.go('/hisaab'),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(TijoriSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.todaysSales,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TijoriText.labelMd(context),
                              ),
                            ),
                            const SizedBox(width: TijoriSpacing.sm),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: TijoriSpacing.sm,
                                  vertical: TijoriSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: TijoriColors.successSoft,
                                  borderRadius: TijoriRadius.fullAll,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.trending_up_rounded,
                                      size: 16,
                                      color: TijoriColors.success,
                                    ),
                                    const SizedBox(width: TijoriSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        l10n.counterActive,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TijoriText.labelSm(
                                          context,
                                        ).copyWith(color: TijoriColors.success),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TijoriSpacing.sm),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            formatInr(todaySalesPaise),
                            style: TijoriText.amount(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (draft.lines.isNotEmpty) ...[
                const SizedBox(height: TijoriSpacing.sm),
                InkWell(
                  borderRadius: TijoriRadius.mdAll,
                  onTap: () => context.push('/confirm'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: TijoriSpacing.md,
                      vertical: TijoriSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: TijoriColors.warningSurface,
                      borderRadius: TijoriRadius.mdAll,
                      border: Border.all(color: TijoriColors.warningBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_note_rounded,
                          color: TijoriColors.primary,
                        ),
                        const SizedBox(width: TijoriSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.draftBillItems(draft.lines.length),
                            style: TijoriText.labelMd(context)
                                .copyWith(color: TijoriColors.primary),
                          ),
                        ),
                        Text(
                          formatInr(draft.totalPaise),
                          style: TijoriText.labelLg(context)
                              .copyWith(fontFeatures: TijoriText.tabular),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // Signature Voice Dial centrepiece
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    VoiceDial(
                      state: VoiceDialState.idle,
                      size: TijoriSpacing.dialLarge,
                      semanticLabel: l10n.speakToCreateBill,
                      onTap: () => context.push('/listening'),
                    ),
                    const SizedBox(height: TijoriSpacing.md),
                    Text(
                      l10n.speakToCreateBill,
                      textAlign: TextAlign.center,
                      style: TijoriText.titleMd(context),
                    ),
                    const SizedBox(height: TijoriSpacing.xs),
                    TextButton.icon(
                      onPressed: () => context.push('/manual-entry'),
                      icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                      label: Text(l10n.orEnterManually),
                    ),
                  ],
                ),
              ),

              // Quick action chips (matches Stitch Counter screen)
              _QuickActionTile(
                icon: Icons.mic_rounded,
                label: l10n.createBill,
                onTap: () => context.push('/listening?mode=full_bill'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              _QuickActionTile(
                icon: Icons.add_a_photo_outlined,
                label: l10n.addNewStock,
                onTap: () => context.push('/stock/new'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              _QuickActionTile(
                icon: Icons.receipt_long_outlined,
                label: l10n.todaysBills,
                onTap: () => context.push('/bills'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: TijoriSpacing.minTouch,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          backgroundColor: TijoriColors.surface,
          side: const BorderSide(color: TijoriColors.hairline),
          shape: RoundedRectangleBorder(borderRadius: TijoriRadius.mdAll),
        ),
        child: Row(
          children: [
            Icon(icon, color: TijoriColors.primary, size: 22),
            const SizedBox(width: TijoriSpacing.sm),
            Expanded(child: Text(label, style: TijoriText.labelLg(context))),
            const Icon(Icons.chevron_right_rounded, color: TijoriColors.muted),
          ],
        ),
      ),
    );
  }
}
