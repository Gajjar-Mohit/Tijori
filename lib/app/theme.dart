import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens sourced directly from DESIGN.md.
///
/// Screens and widgets must reference these tokens instead of hard-coding
/// colours, radii, spacing, or font sizes.
abstract final class TijoriColors {
  static const Color primary = Color(0xFF0A2A55); // Ink navy
  static const Color secondary = Color(0xFF2F5BEA); // Voice blue
  static const Color tertiary = Color(0xFFFF8A3D); // Saffron
  static const Color neutral = Color(0xFFF6F7EE); // Warm paper
  static const Color surface = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF5B6478);
  static const Color success = Color(0xFF147A4B);
  static const Color warningSurface = Color(0xFFFFF1DC);
  static const Color danger = Color(0xFFB3261E);

  static const Color hairline = Color(0x1A0A2A55); // 10% ink navy
  static const Color border = Color(0x330A2A55); // 20% ink navy
  static const Color warningBorder = Color(0x66FF8A3D); // 40% saffron
  static const Color dangerSoft = Color(0x1AB3261E);
  static const Color dangerBorder = Color(0x4DB3261E);
  static const Color successSoft = Color(0x14147A4B);
  static const Color secondarySoft = Color(0x142F5BEA);
  static const Color shadow = Color(0x0A0A2A55);

  /// Only allowed on the Voice Dial and a faint glow behind it.
  static const LinearGradient voiceDialGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, tertiary],
  );
}

abstract final class TijoriRadius {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double full = 999;

  static final BorderRadius smAll = BorderRadius.circular(sm);
  static final BorderRadius mdAll = BorderRadius.circular(md);
  static final BorderRadius lgAll = BorderRadius.circular(lg);
  static final BorderRadius fullAll = BorderRadius.circular(full);
}

abstract final class TijoriSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double minTouch = 56;
  static const double dialSmall = 64;
  static const double dialMedium = 112;
  static const double dialLarge = 160;
}

abstract final class TijoriDurations {
  static const Duration stateChange = Duration(milliseconds: 150);
  static const Duration dialSweep = Duration(milliseconds: 600);
}

/// Custom text styles aligned to DESIGN.md & Stitch type scale.
abstract final class TijoriText {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const List<String> _indicFallbacks = [
    'Noto Sans Devanagari',
    'Noto Sans Gujarati',
    'Noto Sans Bengali',
    'Noto Sans Tamil',
    'Noto Sans Telugu',
    'Noto Sans Kannada',
    'Noto Sans Malayalam',
    'Noto Sans Gurmukhi',
    'Noto Sans Oriya',
    'Noto Sans Arabic',
    'sans-serif',
  ];

  static TextStyle headlineLg(BuildContext context) =>
      Theme.of(context).textTheme.displaySmall!;
  static TextStyle headline(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!;
  static TextStyle headlineSm(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!;
  static TextStyle titleMd(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!;
  static TextStyle bodyLg(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge!;
  static TextStyle body(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!;
  static TextStyle labelLg(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!;
  static TextStyle labelMd(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium!;
  static TextStyle labelSm(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall!;

  static TextStyle amount(BuildContext context) =>
      Theme.of(context).textTheme.displayMedium!
          .copyWith(fontFeatures: tabular);

  static TextStyle amountMobile(BuildContext context) =>
      Theme.of(context).textTheme.displaySmall!
          .copyWith(fontSize: 32, height: 38 / 32, fontFeatures: tabular);

  static TextStyle rowAmount(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!
          .copyWith(fontFeatures: tabular);

  static TextTheme buildTextTheme({bool useGoogleFonts = true}) {
    TextStyle dmSans(double size, double lineHeight, FontWeight weight) {
      final base = TextStyle(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: TijoriColors.primary,
        fontFamilyFallback: _indicFallbacks,
      );
      if (!useGoogleFonts) return base;
      return GoogleFonts.dmSans(textStyle: base);
    }

    TextStyle inter(
      double size,
      double lineHeight,
      FontWeight weight, {
      Color color = TijoriColors.primary,
    }) {
      final base = TextStyle(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: color,
        fontFamilyFallback: _indicFallbacks,
      );
      if (!useGoogleFonts) return base;
      return GoogleFonts.inter(textStyle: base);
    }

    return TextTheme(
      displayMedium: dmSans(40, 48, FontWeight.w700),
      displaySmall: dmSans(28, 34, FontWeight.w700),
      headlineMedium: dmSans(24, 32, FontWeight.w700),
      headlineSmall: dmSans(20, 28, FontWeight.w700),
      titleMedium: dmSans(18, 24, FontWeight.w700),
      bodyLarge: inter(18, 26, FontWeight.w400),
      bodyMedium: inter(16, 24, FontWeight.w400),
      labelLarge: dmSans(16, 22, FontWeight.w700),
      labelMedium: inter(14, 20, FontWeight.w600, color: TijoriColors.muted),
      labelSmall: inter(12, 16, FontWeight.w600, color: TijoriColors.muted),
    );
  }
}

/// Builds the Material 3 theme for Tijori.
///
/// Set [useGoogleFonts] to `false` in widget/unit tests so fonts never try
/// to fetch over the network.
ThemeData buildTijoriTheme({bool useGoogleFonts = true}) {
  final textTheme = TijoriText.buildTextTheme(useGoogleFonts: useGoogleFonts);
  const colorScheme = ColorScheme.light(
    primary: TijoriColors.primary,
    onPrimary: TijoriColors.surface,
    secondary: TijoriColors.secondary,
    onSecondary: TijoriColors.surface,
    tertiary: TijoriColors.tertiary,
    onTertiary: TijoriColors.primary,
    surface: TijoriColors.surface,
    onSurface: TijoriColors.primary,
    onSurfaceVariant: TijoriColors.muted,
    error: TijoriColors.danger,
    onError: TijoriColors.surface,
    outline: TijoriColors.border,
    outlineVariant: TijoriColors.hairline,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: TijoriColors.neutral,
    textTheme: textTheme,
    dividerColor: TijoriColors.hairline,
    appBarTheme: AppBarTheme(
      backgroundColor: TijoriColors.neutral,
      foregroundColor: TijoriColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: TijoriColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: TijoriRadius.mdAll,
        side: const BorderSide(color: TijoriColors.hairline),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: TijoriColors.primary,
        foregroundColor: TijoriColors.surface,
        minimumSize: const Size(0, TijoriSpacing.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: TijoriSpacing.lg),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: TijoriRadius.mdAll),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: TijoriColors.surface,
        foregroundColor: TijoriColors.primary,
        minimumSize: const Size(0, TijoriSpacing.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: TijoriSpacing.md),
        side: const BorderSide(color: TijoriColors.border),
        shape: RoundedRectangleBorder(borderRadius: TijoriRadius.mdAll),
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TijoriColors.neutral,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: TijoriSpacing.md,
        vertical: TijoriSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: TijoriRadius.mdAll,
        borderSide: const BorderSide(color: TijoriColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: TijoriRadius.mdAll,
        borderSide: const BorderSide(color: TijoriColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: TijoriRadius.mdAll,
        borderSide: const BorderSide(color: TijoriColors.primary, width: 1.5),
      ),
    ),
  );
}
