import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tijori/app/app_providers.dart';
import 'package:tijori/core/stock/product_matcher.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/core/voice/fake_voice_services.dart';
import 'package:tijori/core/voice/shop_agent.dart';
import 'package:tijori/core/voice/speech_to_text.dart';
import 'package:tijori/core/voice/voice_providers.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/repositories/shop_repository.dart';
import 'package:tijori/data/sarvam/sarvam_shop_agent.dart';
import 'package:tijori/features/billing/application/bill_draft_controller.dart';
import 'package:tijori/features/billing/presentation/counter_screen.dart';
import 'package:tijori/features/stock/presentation/order_list_screen.dart';
import 'package:tijori/features/voice/application/voice_session_controller.dart';
import 'package:tijori/features/voice/presentation/listening_screen.dart';
import 'package:tijori/l10n/app_localizations.dart';

class _RecordingAgent extends SarvamShopAgent {
  _RecordingAgent() : super(apiKey: 'test');

  final List<String> seenTranscripts = [];
  List<AgentAction>? nextActions = const [];

  @override
  Future<List<AgentAction>?> understand(
    String transcript,
    AgentContext context,
  ) async {
    seenTranscripts.add(transcript);
    return nextActions;
  }
}

class _RealLikeStt implements SpeechToText {
  bool _listening = false;

  @override
  bool get isDemo => false;

  @override
  bool get isListening => _listening;

  @override
  Stream<TranscriptEvent> get transcripts => const Stream.empty();

  @override
  Future<void> start({String languageCode = 'hi-IN'}) async {
    _listening = true;
  }

  @override
  Future<void> stop() async {
    _listening = false;
  }

  @override
  void dispose() {}
}

Widget _wrapRouter(GoRouter router, ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Figma BugFix S2 — multilingual to English translation', () {
    test('translates Gujarati/Hindi kirana terms into canonical English', () {
      expect(translateSpokenItemToEnglish('marchu'), 'chili powder');
      expect(translateSpokenItemToEnglish('lal marchu'), 'chili powder');
      expect(translateSpokenItemToEnglish('લાલ મરચું'), 'chili powder');
      expect(translateSpokenItemToEnglish('chokha'), 'rice');
      expect(translateSpokenItemToEnglish('mithu'), 'salt');
      expect(translateSpokenItemToEnglish('haldar'), 'turmeric');
      expect(translateSpokenItemToEnglish('singtel'), 'groundnut oil');
    });

    test('Tran kilo marchu matches English chili powder product', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = ShopRepository(db);
      await repo.createStore(
        name: 'Mg Store',
        category: 'kirana',
        seedStarterItems: false,
      );
      await repo.upsertProduct(
        name: 'Everest tikhalal chili powder',
        unit: MeasureUnit.weight,
        sellingPricePaise: 32000,
      );
      final agent = _RecordingAgent()..nextActions = const [];
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          shopAgentProvider.overrideWithValue(agent),
          speechToTextProvider.overrideWithValue(FakeSpeechToText()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final session = container.read(voiceSessionControllerProvider.notifier);
      await session.handleFinalTranscript('Tran kilo marchu.');

      final lines = container.read(billDraftControllerProvider).lines;
      expect(lines, hasLength(1));
      expect(lines.single.name, 'Everest tikhalal chili powder');
      expect(lines.single.baseQuantity, 3000);
      expect(lines.single.lineTotalPaise, 96000);
    });
  });

  group('Figma BugFix S5 — udhaar query never opens Today summary', () {
    late AppDatabase db;
    late ShopRepository repo;
    late _RecordingAgent agent;
    late ProviderContainer container;
    late VoiceSessionController session;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = ShopRepository(db);
      await repo.createStore(
        name: 'Mg Store',
        category: 'kirana',
        seedStarterItems: false,
      );
      final c = await repo.createCustomer(name: 'Ramesh Patel');
      await repo.recordKhataEntry(
        customerId: c.id,
        entryType: 'udhaar',
        amountPaise: 45000,
      );
      agent = _RecordingAgent();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          shopAgentProvider.overrideWithValue(agent),
          speechToTextProvider.overrideWithValue(FakeSpeechToText()),
        ],
      );
      session = container.read(voiceSessionControllerProvider.notifier);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('Kitne ka udhaar baaki hai returns udhaar total locally', () async {
      await session.handleFinalTranscript('Kitne ka udhaar baaki hai?');
      final state = container.read(voiceSessionControllerProvider);
      expect(state.summaryRequestedSeq, 0);
      expect(state.message, contains('Total udhaar'));
      expect(state.message, contains('450'));
      expect(agent.seenTranscripts, isEmpty);
    });

    test(
      'misclassified AskTodaySummary for udhaar question is rerouted',
      () async {
        agent.nextActions = const [AskTodaySummary()];
        await session.handleFinalTranscript('Suresh ka udhaar kitna hai?');
        final state = container.read(voiceSessionControllerProvider);
        expect(state.summaryRequestedSeq, 0);
        expect(state.message, contains('Total udhaar'));
      },
    );

    test(
      'system prompt mandates English DB and separates udhaar vs summary',
      () {
        final req = shopAgentRequest(
          'Tran kilo marchu',
          const AgentContext(products: ['Everest tikhalal chili powder']),
        );
        final system =
            ((req['messages'] as List).first as Map)['content'] as String;
        expect(system, contains('ALWAYS stored in English'));
        expect(system, contains('marchu'));
        expect(system, contains('kitne ka udhaar baaki hai'));
        expect(system, contains('NEVER use today_summary for udhaar'));
      },
    );
  });

  group('Figma BugFix S6 — random words feedback and token saving', () {
    late AppDatabase db;
    late ShopRepository repo;
    late _RecordingAgent agent;
    late FakeSpeechToText stt;
    late ProviderContainer container;
    late VoiceSessionController session;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = ShopRepository(db);
      await repo.createStore(
        name: 'Mg Store',
        category: 'kirana',
        seedStarterItems: false,
      );
      agent = _RecordingAgent()..nextActions = const [];
      stt = FakeSpeechToText();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          shopAgentProvider.overrideWithValue(agent),
          speechToTextProvider.overrideWithValue(stt),
        ],
      );
      session = container.read(voiceSessionControllerProvider.notifier);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('Do cartoon shows feedback and pauses mic on second miss', () async {
      await session.startListening();
      await session.handleFinalTranscript('Do cartoon.');
      final first = container.read(voiceSessionControllerProvider);
      expect(first.unrecognized, isTrue);
      expect(first.message, contains('Do cartoon.'));
      expect(first.micPaused, isFalse);

      await session.handleFinalTranscript('bla random');
      final second = container.read(voiceSessionControllerProvider);
      expect(second.unrecognized, isTrue);
      expect(second.micPaused, isTrue);
      expect(stt.isListening, isFalse);
      expect(second.message, contains('Mic paused'));
    });

    test('pure filler words skip Sarvam agent call completely', () async {
      await session.handleFinalTranscript('hello');
      final state = container.read(voiceSessionControllerProvider);
      expect(agent.seenTranscripts, isEmpty);
      expect(state.unrecognized, isTrue);
      expect(state.message, isNotEmpty);
    });
  });

  group('Figma BugFix S1, S3, S4 — navigation routes', () {
    testWidgets('S1: Create bill pushes /listening without mode=full_bill', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase(NativeDatabase.memory());
      final repo = ShopRepository(db);
      await tester.runAsync(
        () => repo.createStore(
          name: 'Mg Store',
          category: 'kirana',
          seedStarterItems: false,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          speechToTextProvider.overrideWithValue(_RealLikeStt()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      Uri? pushedUri;
      final router = GoRouter(
        initialLocation: '/counter',
        routes: [
          GoRoute(path: '/counter', builder: (_, _) => const CounterScreen()),
          GoRoute(
            path: '/listening',
            builder: (_, state) {
              pushedUri = state.uri;
              return const Scaffold(body: Text('Listening'));
            },
          ),
        ],
      );

      await tester.pumpWidget(_wrapRouter(router, container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Create bill'));
      await tester.pumpAndSettle();

      expect(pushedUri, isNotNull);
      expect(pushedUri!.path, '/listening');
      expect(pushedUri!.queryParameters.containsKey('mode'), isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('S3: Stop button returns home even in real non-demo STT mode', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = ShopRepository(db);
      await tester.runAsync(
        () => repo.createStore(
          name: 'Mg Store',
          category: 'kirana',
          seedStarterItems: false,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          shopAgentProvider.overrideWithValue(null),
          speechToTextProvider.overrideWithValue(_RealLikeStt()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      final router = GoRouter(
        initialLocation: '/listening',
        routes: [
          GoRoute(
            path: '/counter',
            builder: (_, _) => const Scaffold(body: Text('Counter Home')),
          ),
          GoRoute(
            path: '/listening',
            builder: (_, _) => const ListeningScreen(),
          ),
        ],
      );

      await tester.pumpWidget(_wrapRouter(router, container));
      // VoiceDial animates continuously while listening, so pump fixed frames.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Stop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Counter Home'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('S4: Order list home button navigates to /counter', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = ShopRepository(db);
      await tester.runAsync(
        () => repo.createStore(
          name: 'Mg Store',
          category: 'kirana',
          seedStarterItems: false,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      final router = GoRouter(
        initialLocation: '/stock/orders',
        routes: [
          GoRoute(
            path: '/counter',
            builder: (_, _) => const Scaffold(body: Text('Counter Home')),
          ),
          GoRoute(
            path: '/stock',
            builder: (_, _) => const Scaffold(body: Text('Stock Screen')),
          ),
          GoRoute(
            path: '/stock/orders',
            builder: (_, _) => const OrderListScreen(),
          ),
        ],
      );

      await tester.pumpWidget(_wrapRouter(router, container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Counter'));
      await tester.pumpAndSettle();

      expect(find.text('Counter Home'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
