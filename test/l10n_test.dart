import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tijori/app/app.dart';
import 'package:tijori/app/app_providers.dart';
import 'package:tijori/core/l10n/catalog_localizer.dart';
import 'package:tijori/core/l10n/supported_languages.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/database/seed_data.dart';
import 'package:tijori/l10n/app_localizations.dart';

void main() {
  test(
    'all 13 supported locales load AppLocalizations and translate data',
    () async {
      for (final lang in kSupportedLanguages) {
        final l10n = await AppLocalizations.delegate.load(lang.locale);
        expect(
          l10n.appTitle,
          isNotEmpty,
          reason: 'Missing title for ${lang.code}',
        );
        expect(
          CatalogLocalizer.productName(l10n, 'Aata'),
          isNotEmpty,
          reason: 'Missing Aata for ${lang.code}',
        );
        expect(
          CatalogLocalizer.productName(l10n, 'Custom Biscuit'),
          lang.code == 'en' ? 'Custom Biscuit' : isNot('Custom Biscuit'),
          reason: 'Custom product localization mismatch for ${lang.code}',
        );
      }
    },
  );

  testWidgets('changing language persists in SQLite and updates UI live', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase(NativeDatabase.memory());
    await SeedData.resetAndSeed(db, markOnboardingDone: true);
    addTearDown(db.close);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TijoriApp(useGoogleFonts: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Today's sales"), findsOneWidget);

    await container
        .read(shopRepositoryProvider)
        .updateSettings(languageCode: 'hi');
    await tester.pumpAndSettle();
    expect(find.text('आज की बिक्री'), findsOneWidget);
    expect(
      (await container.read(shopRepositoryProvider).getSettings())
          ?.languageCode,
      'hi',
    );

    await container
        .read(shopRepositoryProvider)
        .updateSettings(languageCode: 'gu');
    await tester.pumpAndSettle();
    expect(find.text('આજનું વેચાણ'), findsOneWidget);
    expect(
      (await container.read(shopRepositoryProvider).getSettings())
          ?.languageCode,
      'gu',
    );
  });
}
