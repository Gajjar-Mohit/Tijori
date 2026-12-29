import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/core/voice/command_validator.dart';
import 'package:tijori/core/voice/fake_voice_services.dart';
import 'package:tijori/core/voice/voice_command.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/features/billing/domain/bill_draft.dart';

void main() {
  final parser = FakeIntentParser();
  final validator = CommandValidator();
  final now = DateTime.utc(2026, 1, 1);
  final catalog = <Product>[
    Product(
      id: 'p-1',
      storeId: 's-1',
      idempotencyKey: 'k-p-1',
      name: 'Aata',
      aliases: 'atta,wheat',
      unitKey: 'weight',
      sellingPricePaise: 4200,
      costPricePaise: 3800,
      stockBaseQty: 38000,
      lowStockThresholdBaseQty: 5000,
      isDemo: true,
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p-2',
      storeId: 's-1',
      idempotencyKey: 'k-p-2',
      name: 'Toor dal',
      aliases: 'toor,dal',
      unitKey: 'weight',
      sellingPricePaise: 14000,
      costPricePaise: 12800,
      stockBaseQty: 24000,
      lowStockThresholdBaseQty: 5000,
      isDemo: true,
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p-3',
      storeId: 's-1',
      idempotencyKey: 'k-p-3',
      name: 'Jeera',
      aliases: 'cumin',
      unitKey: 'weight',
      sellingPricePaise: 36000,
      costPricePaise: null,
      stockBaseQty: 6000,
      lowStockThresholdBaseQty: 2000,
      isDemo: true,
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p-4',
      storeId: 's-1',
      idempotencyKey: 'k-p-4',
      name: 'Cheeni',
      aliases: 'sugar',
      unitKey: 'weight',
      sellingPricePaise: 4500,
      costPricePaise: 4100,
      stockBaseQty: 4000,
      lowStockThresholdBaseQty: 5000,
      isDemo: true,
      createdAt: now,
      updatedAt: now,
    ),
    Product(
      id: 'p-5',
      storeId: 's-1',
      idempotencyKey: 'k-p-5',
      name: 'Tel',
      aliases: 'oil',
      unitKey: 'volume',
      sellingPricePaise: 15500,
      costPricePaise: 14800,
      stockBaseQty: 3000,
      lowStockThresholdBaseQty: 5000,
      isDemo: true,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  test('parses and validates 5-item bill totaling ₹1,111', () async {
    final cmd = await parser.parse(
      transcript: '3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel',
      currentDraft: const BillDraft(idempotencyKey: 'k1'),
    );
    expect(cmd, isA<CreateBillCommand>());
    final outcome = validator.apply(
      command: cmd,
      draft: const BillDraft(idempotencyKey: 'k1'),
      catalog: catalog,
    );
    expect(outcome, isA<DraftUpdatedOutcome>());
    final draft = (outcome as DraftUpdatedOutcome).draft;
    expect(draft.lines.length, 5);
    expect(draft.totalPaise, 111100);
    expect(draft.hasDoubts, isFalse);
  });

  test('asks with two choices on unclear quantity ("5 jeera")', () async {
    final cmd = await parser.parse(
      transcript: '5 jeera',
      currentDraft: const BillDraft(idempotencyKey: 'k2'),
    );
    final outcome = validator.apply(
      command: cmd,
      draft: const BillDraft(idempotencyKey: 'k2'),
      catalog: catalog,
    );
    expect(outcome, isA<NeedsClarificationOutcome>());
    final draft = (outcome as NeedsClarificationOutcome).draft!;
    expect(draft.lines.single.doubt?.kind, DoubtKind.quantityOrUnit);
    expect(draft.lines.single.doubt?.choices.length, 2);
    expect(draft.lines.single.doubt!.choices[0].label, '500 g');
    expect(draft.lines.single.doubt!.choices[1].label, '5 kg');
  });

  test(
    'asks price for unknown item ("1 kilo sabudana") and accepts reply',
    () async {
      final cmd = await parser.parse(
        transcript: '1 kilo sabudana',
        currentDraft: const BillDraft(idempotencyKey: 'k3'),
      );
      final outcome = validator.apply(
        command: cmd,
        draft: const BillDraft(idempotencyKey: 'k3'),
        catalog: catalog,
      );
      expect(outcome, isA<NeedsClarificationOutcome>());
      final draft = (outcome as NeedsClarificationOutcome).draft!;
      expect(draft.lines.single.doubt?.kind, DoubtKind.missingPrice);
      expect(draft.lines.single.doubt?.priceChoicesPaise, isEmpty);
      expect(draft.canSave, isFalse);

      final reply = await parser.parse(
        transcript: 'sabudana 95 rupees per kg',
        currentDraft: draft,
      );
      final updated = validator.apply(
        command: reply,
        draft: draft,
        catalog: catalog,
      );
      expect(updated, isA<DraftUpdatedOutcome>());
      final fixed = (updated as DraftUpdatedOutcome).draft;
      expect(fixed.lines.single.unitPricePaise, 9500);
      expect(fixed.hasDoubts, isFalse);
    },
  );

  test(
    'parses real Sarvam Romanized transcripts with Hindi/Gujarati number words',
    () async {
      final c1 = await parser.parse(
        transcript: 'Ek kilo aata, do kilo cheeni.',
        currentDraft: const BillDraft(idempotencyKey: 'k4'),
      );
      final o1 = validator.apply(
        command: c1,
        draft: const BillDraft(idempotencyKey: 'k4'),
        catalog: catalog,
      );
      expect(o1, isA<DraftUpdatedOutcome>());
      final d1 = (o1 as DraftUpdatedOutcome).draft;
      expect(d1.lines.length, 2);
      expect(d1.totalPaise, 4200 + 9000);

      final c2 = await parser.parse(
        transcript: 'Teen kilo aata, chaar kilo tuar daal.',
        currentDraft: const BillDraft(idempotencyKey: 'k5'),
      );
      final o2 = validator.apply(
        command: c2,
        draft: const BillDraft(idempotencyKey: 'k5'),
        catalog: catalog,
      );
      expect(o2, isA<DraftUpdatedOutcome>());
      final d2 = (o2 as DraftUpdatedOutcome).draft;
      expect(d2.lines.length, 2);
      expect(d2.totalPaise, 12600 + 56000);
    },
  );

  test('detects localized summary queries with zero LLM tokens', () async {
    for (final phrase in [
      "what is today's summary",
      'todays sales',
      'aaj ka hisaab',
      'आज का हिसाब',
      'आज की बिक्री',
      'આજનો હિસાબ',
      'આજનું વેચાણ',
    ]) {
      final cmd = await parser.parse(
        transcript: phrase,
        currentDraft: const BillDraft(idempotencyKey: 'k-sum'),
      );
      expect(cmd, isA<GetReportCommand>(), reason: 'Failed for: $phrase');
    }
  });

  test(
    'strips filler words and never creates filler/unit-only bill lines',
    () async {
      for (final junk in ['wala', 'pack wala', 'ka pack', 'kg', '10 kg wala']) {
        expect(
          cleanSpokenItemName(junk),
          isNull,
          reason: 'Should reject: $junk',
        );
      }
      expect(
        cleanSpokenItemName('pack dettol original soap'),
        'dettol original soap',
      );
      expect(cleanSpokenItemName('tata salt wala'), 'tata salt');

      // Defense-in-depth in CommandValidator: even if a parser emits filler
      // items, they are strictly dropped from the bill draft.
      final outcome = validator.apply(
        command: const CreateBillCommand(
          rawTranscript: 'test',
          items: [
            ParsedItemInput(rawName: 'Pack wala', baseQuantity: 1),
            ParsedItemInput(rawName: 'Ka pack', baseQuantity: 1),
            ParsedItemInput(rawName: 'Wala', baseQuantity: 10000),
            ParsedItemInput(rawName: 'Kg', baseQuantity: 1000),
            ParsedItemInput(rawName: 'Aata', baseQuantity: 2000),
          ],
        ),
        draft: const BillDraft(idempotencyKey: 'k-clean'),
        catalog: catalog,
      );
      expect(outcome, isA<DraftUpdatedOutcome>());
      final draft = (outcome as DraftUpdatedOutcome).draft;
      expect(draft.lines.map((l) => l.name), ['Aata']);

      // Complex chained/filler utterance hands off cleanly (UnknownCommand) so
      // SarvamIntentParser invokes Sarvam 105B instead of emitting junk items.
      final messy = await parser.parse(
        transcript: '10 kg wala, 1 kg ka pack, wagh bakri premium leaf tea 5 100 g 2 pack maggi masala noodles',
        currentDraft: const BillDraft(idempotencyKey: 'k-messy'),
      );
      expect(messy, isA<UnknownCommand>());

      // Clean container order parses locally with clean product name.
      final soap = await parser.parse(
        transcript: '2 pack dettol original soap',
        currentDraft: const BillDraft(idempotencyKey: 'k-soap'),
      );
      expect(soap, isA<CreateBillCommand>());
      final soapItem = (soap as CreateBillCommand).items.single;
      expect(soapItem.rawName, 'dettol original soap');
      expect(soapItem.baseQuantity, 2);

      // Spoken compound hundreds fold cleanly: "5 100 g" -> 500 g.
      final tea = await parser.parse(
        transcript: 'paanch sau gram jeera',
        currentDraft: const BillDraft(idempotencyKey: 'k-tea'),
      );
      expect(tea, isA<CreateBillCommand>());
      final teaItem = (tea as CreateBillCommand).items.single;
      expect(teaItem.rawName, 'jeera');
      expect(teaItem.baseQuantity, 500);
    },
  );

  test(
    'strips filler words and never creates filler/unit-only bill lines',
    () async {
      for (final junk in ['wala', 'pack wala', 'ka pack', 'kg', '10 kg wala']) {
        expect(
          cleanSpokenItemName(junk),
          isNull,
          reason: 'Should reject: $junk',
        );
      }
      expect(
        cleanSpokenItemName('pack dettol original soap'),
        'dettol original soap',
      );
      expect(cleanSpokenItemName('tata salt wala'), 'tata salt');

      // Defense-in-depth in CommandValidator: even if a parser emits filler
      // items, they are strictly dropped from the bill draft.
      final outcome = validator.apply(
        command: const CreateBillCommand(
          rawTranscript: 'test',
          items: [
            ParsedItemInput(rawName: 'Pack wala', baseQuantity: 1),
            ParsedItemInput(rawName: 'Ka pack', baseQuantity: 1),
            ParsedItemInput(rawName: 'Wala', baseQuantity: 10000),
            ParsedItemInput(rawName: 'Kg', baseQuantity: 1000),
            ParsedItemInput(rawName: 'Aata', baseQuantity: 2000),
          ],
        ),
        draft: const BillDraft(idempotencyKey: 'k-clean'),
        catalog: catalog,
      );
      expect(outcome, isA<DraftUpdatedOutcome>());
      final draft = (outcome as DraftUpdatedOutcome).draft;
      expect(draft.lines.map((l) => l.name), ['Aata']);

      // Complex chained/filler utterance hands off cleanly (UnknownCommand) so
      // SarvamIntentParser invokes Sarvam 105B instead of emitting junk items.
      final messy = await parser.parse(
        transcript: '10 kg wala, 1 kg ka pack, wagh bakri premium leaf tea 5 100 g 2 pack maggi masala noodles',
        currentDraft: const BillDraft(idempotencyKey: 'k-messy'),
      );
      expect(messy, isA<UnknownCommand>());

      // Clean container order parses locally with clean product name.
      final soap = await parser.parse(
        transcript: '2 pack dettol original soap',
        currentDraft: const BillDraft(idempotencyKey: 'k-soap'),
      );
      expect(soap, isA<CreateBillCommand>());
      final soapItem = (soap as CreateBillCommand).items.single;
      expect(soapItem.rawName, 'dettol original soap');
      expect(soapItem.baseQuantity, 2);

      // Spoken compound hundreds fold cleanly: "5 100 g" -> 500 g.
      final tea = await parser.parse(
        transcript: 'paanch sau gram jeera',
        currentDraft: const BillDraft(idempotencyKey: 'k-tea'),
      );
      expect(tea, isA<CreateBillCommand>());
      final teaItem = (tea as CreateBillCommand).items.single;
      expect(teaItem.rawName, 'jeera');
      expect(teaItem.baseQuantity, 500);

      // Matching a catalog product preserves the catalog unit and converts
      // mismatched ASR count/weight guesses cleanly ("1 pc aata" -> 1 kg aata).
      final mismatched = validator.apply(
        command: const CreateBillCommand(
          rawTranscript: '1 pc aata, 11 kg tel',
          items: [
            ParsedItemInput(
              rawName: 'aata',
              baseQuantity: 1,
              unit: MeasureUnit.count,
            ),
            ParsedItemInput(
              rawName: 'tel',
              baseQuantity: 11000,
              unit: MeasureUnit.weight,
            ),
          ],
        ),
        draft: const BillDraft(idempotencyKey: 'k-unit'),
        catalog: catalog,
      );
      expect(mismatched, isA<DraftUpdatedOutcome>());
      final lines = (mismatched as DraftUpdatedOutcome).draft.lines;
      expect(lines[0].unit, MeasureUnit.weight);
      expect(lines[0].baseQuantity, 1000);
      expect(lines[0].lineTotalPaise, 4200);
      expect(lines[1].unit, MeasureUnit.volume);
      expect(lines[1].baseQuantity, 11000);
      expect(lines[1].lineTotalPaise, 170500);
    },
  );
}
