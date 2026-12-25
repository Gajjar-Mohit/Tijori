import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tijori/app/app.dart';
import 'package:tijori/app/app_providers.dart';
import 'package:tijori/core/voice/fake_voice_services.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/database/seed_data.dart';
import 'package:tijori/features/billing/application/bill_draft_controller.dart';
import 'package:tijori/features/voice/application/voice_session_controller.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    '5 seed items total ₹1,111, change from ₹1,200 is ₹89, stock drops accurately',
    (tester) async {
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

      // Run scripted 5-item voice bill through the exact VoiceSessionController seam.
      final scenario = kFakeVoiceScenarios.firstWhere(
        (s) => s.id == 'full_bill',
      );
      await container
          .read(voiceSessionControllerProvider.notifier)
          .runScenario(scenario);
      await tester.pumpAndSettle();

      final draft = container.read(billDraftControllerProvider);
      expect(draft.lines.length, 5);
      expect(draft.totalPaise, 111100); // ₹1,111

      // Customer pays ₹1,200 -> change is ₹89.
      container
          .read(billDraftControllerProvider.notifier)
          .setCashReceived(120000);
      expect(container.read(billDraftControllerProvider).changePaise, 8900);

      // Save atomically and verify stock dropped.
      final saved = await container
          .read(billDraftControllerProvider.notifier)
          .confirmAndSave();
      expect(saved.bill.totalPaise, 111100);
      expect(saved.bill.changePaise, 8900);

      final products = await container
          .read(shopRepositoryProvider)
          .getProducts();
      int stockOf(String name) =>
          products.firstWhere((p) => p.name == name).stockBaseQty;
      expect(stockOf('Aata'), 35000); // 38 -> 35 kg
      expect(stockOf('Toor dal'), 20000); // 24 -> 20 kg
      expect(stockOf('Jeera'), 5500); // 6 -> 5.5 kg
      expect(stockOf('Cheeni'), 2000); // 4 -> 2 kg
      expect(stockOf('Tel'), 2000); // 3 -> 2 L
    },
  );
}
