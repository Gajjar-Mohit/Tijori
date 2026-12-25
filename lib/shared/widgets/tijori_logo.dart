import 'package:material_ui/material_ui.dart';

/// Tijori brand mark and horizontal lockup rendered from trimmed assets.
///
/// Always uses [BoxFit.contain] so the logo is never clipped.
class TijoriLogo extends StatelessWidget {
  const TijoriLogo({super.key, this.size = 36, this.showWordmark = false});

  /// Logical height of the logo or square size of the vault-dial mark.
  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    if (showWordmark) {
      return Image.asset(
        'assets/icon.png',
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Tijori',
      );
    }

    return Image.asset(
      'assets/mark.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Tijori',
    );
  }
}
