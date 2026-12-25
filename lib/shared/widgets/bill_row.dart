import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Standard bill/list row: 56dp minimum height, hairline divider handled by parent.
class BillRow extends StatelessWidget {
  const BillRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amountText,
    this.amountColor,
    this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final String amountText;
  final Color? amountColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: TijoriSpacing.minTouch),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TijoriSpacing.md,
            vertical: TijoriSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: TijoriText.titleMd(context)),
                    Text(subtitle, style: TijoriText.labelMd(context)),
                  ],
                ),
              ),
              const SizedBox(width: TijoriSpacing.md),
              if (trailing != null)
                trailing!
              else
                Text(
                  amountText,
                  style: TijoriText.rowAmount(context)
                      .copyWith(color: amountColor ?? TijoriColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
