import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/supported_languages.dart';
import '../l10n/app_localizations.dart';
import 'app_providers.dart';
import 'router.dart';
import 'theme.dart';

class TijoriApp extends ConsumerWidget {
  const TijoriApp({super.key, this.useGoogleFonts = true});

  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final languageCode =
        ref.watch(settingsStreamProvider).value?.languageCode ?? 'en';
    final locale = languageForCode(languageCode).locale;

    return MaterialApp.router(
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'Tijori',
      debugShowCheckedModeBanner: false,
      theme: buildTijoriTheme(useGoogleFonts: useGoogleFonts),
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: kSupportedLocales,
      routerConfig: router,
    );
  }
}
