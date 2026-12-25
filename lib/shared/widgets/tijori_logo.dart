import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Compact vault-dial brand mark matching DESIGN.md.
class TijoriLogo extends StatelessWidget {
  const TijoriLogo({super.key, this.size = 36, this.showWordmark = false});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: TijoriColors.surface,
        borderRadius: BorderRadius.circular(TijoriRadius.sm),
        border: Border.all(color: TijoriColors.primary, width: 1.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.66,
            height: size * 0.66,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TijoriColors.primary, width: 1.5),
            ),
          ),
          Container(
            width: size * 0.30,
            height: size * 0.30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: TijoriColors.voiceDialGradient,
            ),
          ),
        ],
      ),
    );

    if (!showWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: TijoriSpacing.sm),
        Text('Tijori', style: TijoriText.headlineSm(context)),
      ],
    );
  }
}
