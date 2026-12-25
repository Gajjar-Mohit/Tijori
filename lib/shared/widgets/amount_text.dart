import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/money.dart';

/// Displays an Indian-grouped rupee amount with tabular figures.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.paise,
    this.style,
    this.color,
    this.textAlign = TextAlign.end,
  });

  final int paise;
  final TextStyle? style;
  final Color? color;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? TijoriText.rowAmount(context);
    return Text(
      formatInr(paise),
      textAlign: textAlign,
      style: baseStyle.copyWith(
        color: color ?? baseStyle.color ?? TijoriColors.primary,
        fontFeatures: TijoriText.tabular,
      ),
    );
  }
}
