import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../shared/widgets/voice_dial.dart';
import 'theme.dart';

/// Persistent bottom navigation shell: Counter, Stock, (Voice Dial), Khata, Hisaab.
class ScaffoldShell extends StatelessWidget {
  const ScaffoldShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: TijoriColors.surface,
            border: Border(top: BorderSide(color: TijoriColors.hairline)),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: TijoriSpacing.sm,
            vertical: TijoriSpacing.xs,
          ),
          child: SizedBox(
            height: TijoriSpacing.dialSmall + TijoriSpacing.sm,
            child: Row(
              children: [
                _NavItem(
                  icon: Icons.storefront_rounded,
                  label: l10n.navCounter,
                  selected: current == 0,
                  onTap: () => _goBranch(0),
                ),
                _NavItem(
                  icon: Icons.inventory_2_rounded,
                  label: l10n.navStock,
                  selected: current == 1,
                  onTap: () => _goBranch(1),
                ),
                Expanded(
                  child: Center(
                    heightFactor: 1,
                    child: VoiceDial(
                      state: VoiceDialState.idle,
                      size: TijoriSpacing.dialSmall,
                      showGlow: false,
                      semanticLabel: l10n.speakToCreateBill,
                      onTap: () => context.push('/listening'),
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.menu_book_rounded,
                  label: l10n.navKhata,
                  selected: current == 2,
                  onTap: () => _goBranch(2),
                ),
                _NavItem(
                  icon: Icons.receipt_long_rounded,
                  label: l10n.navHisaab,
                  selected: current == 3,
                  onTap: () => _goBranch(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? TijoriColors.primary : TijoriColors.muted;
    return Expanded(
      child: InkWell(
        borderRadius: TijoriRadius.mdAll,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: TijoriSpacing.minTouch),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TijoriText.labelSm(context).copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
