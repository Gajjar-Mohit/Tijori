import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Doubtful row card with warning surface, question, and large choice chips.
class DoubtfulRow extends StatelessWidget {
  const DoubtfulRow({
    super.key,
    required this.title,
    required this.question,
    required this.amountText,
    required this.choices,
  });

  final String title;
  final String question;
  final String amountText;
  final List<DoubtChoiceButton> choices;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TijoriSpacing.md),
      decoration: BoxDecoration(
        color: TijoriColors.warningSurface,
        border: Border.symmetric(
          horizontal: BorderSide(color: TijoriColors.warningBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TijoriText.titleMd(context)),
                    const SizedBox(height: TijoriSpacing.xs),
                    Text(question, style: TijoriText.labelLg(context)),
                  ],
                ),
              ),
              Text(amountText, style: TijoriText.rowAmount(context)),
            ],
          ),
          const SizedBox(height: TijoriSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < choices.length; i++) ...[
                if (i > 0) const SizedBox(width: TijoriSpacing.sm),
                Expanded(child: choices[i]),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class DoubtChoiceButton extends StatelessWidget {
  const DoubtChoiceButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: TijoriSpacing.minTouch,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected
              ? TijoriColors.primary
              : TijoriColors.surface,
          foregroundColor: selected
              ? TijoriColors.surface
              : TijoriColors.primary,
          side: BorderSide(
            color: selected ? TijoriColors.primary : TijoriColors.border,
          ),
          shape: RoundedRectangleBorder(borderRadius: TijoriRadius.mdAll),
        ),
        child: Text(
          label,
          style: TijoriText.labelLg(context).copyWith(
            color: selected ? TijoriColors.surface : TijoriColors.primary,
            fontFeatures: TijoriText.tabular,
          ),
        ),
      ),
    );
  }
}
