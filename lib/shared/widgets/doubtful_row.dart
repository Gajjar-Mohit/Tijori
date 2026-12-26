import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Doubtful row card with warning surface, question, choice buttons, or a
/// custom decimal input widget (e.g. variable selling price entry).
class DoubtfulRow extends StatelessWidget {
  const DoubtfulRow({
    super.key,
    required this.title,
    required this.question,
    required this.amountText,
    this.choices = const [],
    this.customInput,
    this.onRemove,
  });

  final String title;
  final String question;
  final String amountText;
  final List<DoubtChoiceButton> choices;
  final Widget? customInput;
  final VoidCallback? onRemove;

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
              if (onRemove != null) ...[
                const SizedBox(width: TijoriSpacing.xs),
                IconButton(
                  tooltip: 'Remove',
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: TijoriColors.danger,
                  ),
                ),
              ],
            ],
          ),
          if (choices.isNotEmpty) ...[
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
          if (customInput != null) ...[
            const SizedBox(height: TijoriSpacing.sm),
            customInput!,
          ],
        ],
      ),
    );
  }
}

/// Inline floating-point rupee rate input used instead of fixed price chips.
class InlinePriceInput extends StatefulWidget {
  const InlinePriceInput({
    super.key,
    required this.unitLabel,
    required this.onSubmitted,
    this.buttonLabel = 'Set',
  });

  final String unitLabel;
  final ValueChanged<int> onSubmitted;
  final String buttonLabel;

  @override
  State<InlinePriceInput> createState() => _InlinePriceInputState();
}

class _InlinePriceInputState extends State<InlinePriceInput> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _apply() {
    final text = _ctrl.text.trim();
    final cleaned = text.replaceAll('₹', '').replaceAll(',', '');
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
    if (match == null) {
      setState(() => _error = 'Enter a valid amount (e.g. 95.50)');
      return;
    }
    final whole = int.parse(match.group(1)!);
    final frac = int.parse((match.group(2) ?? '').padRight(2, '0'));
    final paise = whole * 100 + frac;
    if (paise <= 0) {
      setState(() => _error = 'Amount must be above ₹0');
      return;
    }
    setState(() => _error = null);
    widget.onSubmitted(paise);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onSubmitted: (_) => _apply(),
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  suffixText: '/${widget.unitLabel}',
                  hintText: '0.00',
                  filled: true,
                  fillColor: TijoriColors.surface,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: TijoriSpacing.sm),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _apply,
                child: Text(widget.buttonLabel),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: TijoriSpacing.xs),
          Text(
            _error!,
            style: TijoriText.labelSm(context)
                .copyWith(color: TijoriColors.danger),
          ),
        ],
      ],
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
