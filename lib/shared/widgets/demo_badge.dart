import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Explicit badge labeling simulated voice, photo reading, or demo seed data.
class DemoBadge extends StatelessWidget {
  const DemoBadge({
    super.key,
    this.label = 'Demo',
    this.icon = Icons.science_outlined,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TijoriSpacing.sm,
        vertical: TijoriSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: TijoriColors.warningSurface,
        borderRadius: TijoriRadius.fullAll,
        border: Border.all(color: TijoriColors.warningBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: TijoriColors.primary),
          const SizedBox(width: TijoriSpacing.xs),
          Text(
            label,
            style: TijoriText.labelSm(context)
                .copyWith(color: TijoriColors.primary),
          ),
        ],
      ),
    );
  }
}
