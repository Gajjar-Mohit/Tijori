import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/app/app_providers.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/core/voice/fake_voice_services.dart';
import 'package:tijori/core/voice/shop_agent.dart';
import 'package:tijori/core/voice/voice_providers.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/repositories/shop_repository.dart';
import 'package:tijori/data/sarvam/sarvam_shop_agent.dart';
import 'package:tijori/features/billing/application/bill_draft_controller.dart';
import 'package:tijori/features/voice/application/pending_action.dart';
import 'package:tijori/features/voice/application/voice_session_controller.dart';

String reply(List<(String, Map<String, Object?>)> calls) => jsonEncode({
  'choices': [
    {
      'message': {
        'tool_calls': [
          for (final (name, args) in calls)
            {
              'function': {'name': name, 'arguments': jsonEncode(args)},
            },
        ],
      },
    },
  ],
});

class _ScriptedAgent extends SarvamShopAgent {
  _ScriptedAgent() : super(apiKey: 'test');

  List<AgentAction> next = const [];

  @override
  Future<List<AgentAction>?> understand(
    String transcript,
    AgentContext context,
  ) async => next;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('reading the model reply', () {
    test('several actions in one sentence', () {
      final actions = parseAgentResponse(
        reply([
          (
            'add_bill_items',
            {
              'items': [
                {'name': 'Cheeni', 'quantity': 2, 'unit': 'kg'},
              ],
            },
          ),
          ('add_expense', {'title': 'Chai', 'amount': 40}),
        ]),
      )!;
      expect((actions[0] as AddBillItems).items.single.baseQuantity, 2000);
      expect((actions[1] as NewExpense).amountPaise, 4000);
    });

    test('one bad call rejects everything', () {
      expect(
        parseAgentResponse(
          reply([
            ('add_expense', {'title': 'Chai', 'amount': 40}),
            ('khata_entry', {'customer': 'Ramesh', 'kind': 'udhaar'}),
          ]),
        ),
        isNull,
      );
      expect(parseAgentResponse('not json'), isNull);
    });
  });

  group('doing what was said', () {
    late AppDatabase db;
    late ShopRepository repo;
    late _ScriptedAgent agent;
    late ProviderContainer container;
    late VoiceSessionController session;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = ShopRepository(db);
      await repo.createStore(
        name: 'Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      await repo.upsertProduct(
        name: 'Cheeni',
        unit: MeasureUnit.weight,
        sellingPricePaise: 4500,
      );
      agent = _ScriptedAgent();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          shopAgentProvider.overrideWithValue(agent),
          // The real one reads the key from secure storage, a phone plugin.
          speechToTextProvider.overrideWithValue(FakeSpeechToText()),
        ],
      );
      session = container.read(voiceSessionControllerProvider.notifier);
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> say(List<AgentAction> actions) {
      agent.next = actions;
      return session.handleFinalTranscript('spoken words');
    }

    List<PendingAction> pending() =>
        container.read(voiceSessionControllerProvider).pending;

    test('udhaar waits for a tap, and a correction replaces it', () async {
      await say(const [
        KhataChange(
          customerName: 'Ramesh',
          amountPaise: 50000,
          isPayment: false,
        ),
      ]);
      await say(const [
        KhataChange(
          customerName: 'Ramesh',
          amountPaise: 60000,
          isPayment: false,
        ),
      ]);
      expect(await repo.getCustomers(), isEmpty);
      final card = pending().single;

      await session.confirmPending(card.id);
      await session.confirmPending(card.id);
      expect((await repo.getCustomers()).single.balanceDuePaise, 60000);
      expect(pending(), isEmpty);
    });

    test('two Sureshes: ask which, with the mic closed until saved', () async {
      for (final name in ['Suresh', 'Suresh Patel']) {
        await repo.createCustomer(name: name);
      }
      final stt = container.read(speechToTextProvider);
      await session.startListening();
      await say(const [
        KhataChange(
          customerName: 'Suresh',
          amountPaise: 50000,
          isPayment: false,
        ),
      ]);
      final choice = container
          .read(voiceSessionControllerProvider)
          .choices
          .single;
      expect(choice.matches, hasLength(2));
      expect(choice.canAddNew, isFalse);
      expect(pending(), isEmpty);
      expect(stt.isListening, isFalse);

      await session.pickCustomer(
        choice,
        choice.matches.firstWhere((c) => c.name == 'Suresh Patel'),
      );
      expect(stt.isListening, isFalse);
      await session.confirmPending(pending().single.id);
      expect(stt.isListening, isTrue);

      final due = {
        for (final c in await repo.getCustomers()) c.name: c.balanceDuePaise,
      };
      expect(due, {'Suresh': 0, 'Suresh Patel': 50000});
    });

    test('stock in updates a product and adds a new one', () async {
      await say(const [
        StockIn([
          SpokenItem(
            name: 'cheeni',
            baseQuantity: 10000,
            unit: MeasureUnit.weight,
            totalPaise: 40000,
          ),
          SpokenItem(name: 'Poha', baseQuantity: 5, unit: MeasureUnit.count),
        ]),
      ]);
      await session.confirmPending(pending().single.id);

      final products = {
        for (final p in await repo.getProducts()) p.name: p,
      };
      expect(products['Cheeni']!.stockBaseQty, 10000);
      expect(products['Cheeni']!.costPricePaise, 4000);
      expect(products['Poha']!.stockBaseQty, 5);
      expect(products['Poha']!.sellingPricePaise, 0);
    });

    test('an amount of goods is converted to a quantity', () async {
      await say(const [
        AddBillItems([SpokenItem(name: 'Cheeni', totalPaise: 9000)]),
      ]);
      final line = container.read(billDraftControllerProvider).lines.single;
      expect(line.baseQuantity, 2000);
      expect(line.lineTotalPaise, 9000);
    });

    test('questions are answered from the shop data', () async {
      await say(const [
        AskStock(['Cheeni']),
      ]);
      expect(
        container.read(voiceSessionControllerProvider).message,
        contains('Cheeni'),
      );
      expect(pending(), isEmpty);
    });
  });
}
