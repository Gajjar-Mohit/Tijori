import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/app/app.dart';
import 'package:tijori/app/app_providers.dart';
import 'package:tijori/app/theme.dart';
import 'package:tijori/core/l10n/supported_languages.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/core/voice/voice_command.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/database/seed_data.dart';
import 'package:tijori/features/billing/application/bill_draft_controller.dart';
import 'package:tijori/features/billing/domain/bill_draft.dart';
import 'package:tijori/features/billing/presentation/confirm_bill_screen.dart';
import 'package:tijori/l10n/app_localizations.dart';

void main() {
  testWidgets('ConfirmBillScreen resolves doubt and enables Yes, save bill', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await SeedData.resetAndSeed(db, markOnboardingDone: true);
    addTearDown(db.close);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    container
        .read(billDraftControllerProvider.notifier)
        .replaceDraft(
          const BillDraft(
            idempotencyKey: 'widget-test-1',
            lines: [
              DraftBillLine(
                lineId: 'l1',
                productId: 3,
                name: 'Jeera',
                unit: MeasureUnit.weight,
                baseQuantity: 500,
                unitPricePaise: 36000,
                doubt: DraftDoubt(
                  kind: DoubtKind.quantityOrUnit,
                  question: '500 g or 5 kg?',
                  choices: [
                    QuantityChoice(
                      label: '500 g',
                      baseQuantity: 500,
                      unit: MeasureUnit.weight,
                    ),
                    QuantityChoice(
                      label: '5 kg',
                      baseQuantity: 5000,
                      unit: MeasureUnit.weight,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildTijoriTheme(useGoogleFonts: false),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: kSupportedLocales,
          home: const ConfirmBillScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('One question left'), findsOneWidget);
    expect(find.text('500 g or 5 kg?'), findsOneWidget);

    final saveBtnBefore = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Yes, save bill'),
    );
    expect(saveBtnBefore.onPressed, isNull);

    await tester.tap(find.text('500 g'));
    await tester.pumpAndSettle();

    expect(find.text('One question left'), findsNothing);
    final saveBtnAfter = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Yes, save bill'),
    );
    expect(saveBtnAfter.onPressed, isNotNull);
  });

  testWidgets(
    'ScaffoldShell bottom bar stays compact and Counter body is visible',
    (tester) async {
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
      expect(find.text('Speak to create a bill'), findsOneWidget);
      expect(find.text('Counter'), findsOneWidget);

      final navBarRect = tester.getRect(find.byType(SafeArea).last);
      expect(navBarRect.height, lessThanOrEqualTo(100));
      expect(navBarRect.top, greaterThan(700));

      final dialRect = tester.getRect(
        find.byKey(const Key('bottom_voice_dial')),
      );
      expect(dialRect.center.dx, closeTo(195.0, 1.0));
    },
  );

  testWidgets(
    'ScaffoldShell bottom bar stays compact and Counter body is visible',
    (tester) async {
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
      expect(find.text('Speak to create a bill'), findsOneWidget);
      expect(find.text('Counter'), findsOneWidget);

      final navBarRect = tester.getRect(find.byType(SafeArea).last);
      expect(navBarRect.height, lessThanOrEqualTo(100));
      expect(navBarRect.top, greaterThan(700));

      final dialRect = tester.getRect(
        find.byKey(const Key('bottom_voice_dial')),
      );
      expect(dialRect.center.dx, closeTo(195.0, 1.0));
    },
  );
}
