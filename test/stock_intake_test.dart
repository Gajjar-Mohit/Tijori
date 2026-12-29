import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tijori/core/hisaab/day_report.dart';
import 'package:tijori/core/stock/product_matcher.dart';
import 'package:tijori/core/stock/quantity_resolver.dart';
import 'package:tijori/core/stock/scanned_document.dart';
import 'package:tijori/core/stock/table_import.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/repositories/day_report_repository.dart';
import 'package:tijori/data/repositories/shop_repository.dart';
import 'package:tijori/data/sarvam/sarvam_document_reader.dart';
import 'package:tijori/data/sarvam/sarvam_summary_speaker.dart';
import 'package:tijori/features/stock/presentation/intake_row.dart';

void main() {
  group('reading', () {
    test('extract result keeps missing values null', () {
      final doc = ScannedDocument.fromExtractResult({
        'supplier_name': null,
        'items': [
          {'name': 'ચોખા', 'quantity': 5, 'unit': 'kg', 'rate': null},
          {'name': 'Amul Butter', 'quantity': null, 'amount': 0},
          {'name': ''},
        ],
      });
      expect(doc.lines.length, 2);
      expect(doc.lines.first.ratePaise, isNull);
      expect(doc.lines.last.quantity, isNull);
      expect(doc.lines.last.amountPaise, isNull);
    });

    test('quantities convert, and doubtful ones are not guessed', () {
      int? resolve(double q, String? unit, MeasureUnit target) =>
          resolveQuantity(
            quantity: q,
            unit: unit,
            name: 'x',
            target: target,
          )?.baseQuantity;
      expect(resolve(10, 'kg', MeasureUnit.weight), 10000);
      expect(resolve(500, 'g', MeasureUnit.weight), 500);
      expect(resolve(1, 'ડબ્બો / 5L', MeasureUnit.volume), 5000);
      expect(resolve(2, 'bag 25 kg', MeasureUnit.weight), 50000);
      expect(resolve(2, 'dozen', MeasureUnit.count), 24);
      expect(resolve(1, 'kg', MeasureUnit.count), isNull);
      expect(resolve(1, 'bag', MeasureUnit.weight), isNull);
    });

    test('matcher refuses ties and weak overlaps', () {
      MatchResult<String>? match(String query, List<String> items) =>
          matchProduct(query: query, items: items, termsOf: (s) => [s]);
      expect(match('Tata Salt 1kg', ['Tata Salt', 'Sugar'])!.isExact, isTrue);
      expect(match('Tata Salt', ['Salt'])!.isExact, isFalse);
      expect(match('oil', ['Mustard Oil', 'Coconut Oil']), isNull);
      expect(match('Basmati Rice', ['Rice Flour Mix']), isNull);
    });

    test('CSV with quotes and Indian headings', () {
      final rows = parseCsv(
        utf8.encode('\uFEFFવસ્તુ,જથ્થો,ભાવ\n"Dal, toor",10 kg,"1,200"\n'),
      );
      final doc = documentFromTable(rows, guessMapping(rows)!);
      expect(doc.lines.single.name, 'Dal, toor');
      expect(doc.lines.single.unit, 'kg');
      expect(doc.lines.single.ratePaise, 120000);
    });

    test('xlsx shared strings and gaps between cells', () {
      final archive = Archive();
      void add(String path, String xml) {
        final data = utf8.encode(xml);
        archive.addFile(ArchiveFile(path, data.length, data));
      }

      add(
        'xl/sharedStrings.xml',
        '<sst><si><t>Item</t></si><si><t>Qty</t></si><si><t>Poha</t></si></sst>',
      );
      add(
        'xl/worksheets/sheet1.xml',
        '<worksheet><sheetData>'
            '<row><c r="A1" t="s"><v>0</v></c><c r="C1" t="s"><v>1</v></c></row>'
            '<row><c r="A2" t="s"><v>2</v></c><c r="C2"><v>5</v></c></row>'
            '</sheetData></worksheet>',
      );
      final rows = parseXlsx(ZipEncoder().encode(archive));
      expect(rows, [
        ['Item', '', 'Qty'],
        ['Poha', '', '5'],
      ]);
      expect(() => parseXlsx([1, 2, 3]), throwsA(isA<TableImportException>()));
    });

    test('extract result handles raw_text, confidence and wrapped values', () {
      final doc = ScannedDocument.fromExtractResult({
        'supplier_name': {'value': 'Mahendra', 'confidence': 0.85},
        'items': [
          {
            'name': {'value': 'ચોખા', 'confidence': 0.62},
            'quantity': 5,
            'unit': 'kg',
            'amount': 350,
            'raw_text': '350/- 5kg ચોખા',
          },
        ],
      });
      expect(doc.supplierName, 'Mahendra');
      expect(doc.lines.single.name, 'ચોખા');
      expect(doc.lines.single.confidence, 0.62);
      expect(doc.lines.single.rawText, '350/- 5kg ચોખા');
      expect(doc.lines.single.amountPaise, 35000);
    });

    test('splitCompoundName detects mixed-script conjunctions', () {
      expect(splitCompoundName('पोहा और रवा'), ['पोहा', 'रवा']);
      expect(splitCompoundName('देसी घी और Amul Butter'), [
        'देसी घी',
        'Amul Butter',
      ]);
      expect(splitCompoundName('ચોખા અને દાળ'), ['ચોખા', 'દાળ']);
      expect(splitCompoundName('Tea & Sugar'), ['Tea', 'Sugar']);
      expect(splitCompoundName('Tata Salt'), ['Tata Salt']);
    });

    test('common script aliases suggest matches without auto-confirming', () {
      final m1 = matchProduct<String>(
        query: 'तुवर दाल',
        items: ['Toor dal', 'Moong dal'],
        termsOf: (s) => [s],
        secondaryTermsOf: (s) => commonScriptAliasesFor([s]),
      );
      expect(m1?.item, 'Toor dal');
      expect(m1?.isExact, isFalse);

      final m2 = matchProduct<String>(
        query: 'સીંગતેલ',
        items: ['Tel', 'Cheeni'],
        termsOf: (s) => [s],
        secondaryTermsOf: (s) => commonScriptAliasesFor([s]),
      );
      expect(m2?.item, 'Tel');
      expect(m2?.isExact, isFalse);

      final m3 = matchProduct<String>(
        query: 'ચોખા',
        items: ['Rice', 'Aata'],
        termsOf: (s) => [s],
        secondaryTermsOf: (s) => commonScriptAliasesFor([s]),
      );
      expect(m3?.item, 'Rice');
      expect(m3?.isExact, isFalse);
    });

    test('reader sends mode, language and auto_orient fields', () async {
      String? capturedBody;
      final client = MockClient.streaming((req, bodyStream) async {
        final bodyBytes = await bodyStream.toBytes();
        if (req.url.path.endsWith('/extract')) {
          capturedBody = utf8.decode(bodyBytes, allowMalformed: true);
          return http.StreamedResponse(
            Stream.value(utf8.encode(jsonEncode({'job_id': 'job-1'}))),
            200,
          );
        }
        if (req.url.path.endsWith('/status')) {
          return http.StreamedResponse(
            Stream.value(utf8.encode(jsonEncode({'status': 'completed'}))),
            200,
          );
        }
        return http.StreamedResponse(
          Stream.value(
            utf8.encode(
              jsonEncode({
                'result': {
                  'supplier_name': 'Mahendra',
                  'items': [
                    {
                      'name': 'ચોખા',
                      'quantity': 5,
                      'unit': 'kg',
                      'amount': 350,
                    },
                  ],
                },
              }),
            ),
          ),
          200,
        );
      });
      final reader = SarvamDocumentReader(
        apiKey: 'test-key',
        client: client,
        pollInterval: Duration.zero,
      );
      try {
        final doc = await reader.read(
          bytes: Uint8List.fromList([1, 2, 3]),
          filename: 'parchi.jpg',
          mode: ExtractMode.advanced,
          language: 'gu-IN',
        );
        expect(doc.supplierName, 'Mahendra');
        expect(doc.lines.single.name, 'ચોખા');
        expect(capturedBody, contains('advanced'));
        expect(capturedBody, contains('gu-IN'));
        expect(capturedBody, contains('auto_orient'));
      } finally {
        reader.dispose();
      }
    });
  });

  group('saving and summary', () {
    late AppDatabase db;
    late ShopRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = ShopRepository(db);
    });
    tearDown(() => db.close());

    test(
      'compound row flags suspicious cost and splits without guessing',
      () async {
        final store = await repo.createStore(
          name: 'Shop',
          category: 'kirana',
          seedStarterItems: false,
        );
        final catalog = await repo.getProducts(storeId: store.id);
        final row = IntakeRow.from(
          const ScannedLine(
            name: 'पोहा और रवा',
            quantity: 500,
            unit: 'g',
            amountPaise: 500000,
          ),
          catalog,
        );
        expect(row.looksCompound, isTrue);
        expect(row.suspiciousCost, isTrue);
        expect(row.problem, '2 items on one line — tap Split');

        final parts = row.splitCompound(catalog);
        expect(parts.map((p) => p.name), ['पोहा', 'रवा']);
        expect(parts.every((p) => p.baseQuantity == null), isTrue);
        expect(parts.every((p) => p.unitCostPaise == null), isTrue);
        expect(parts.first.line.hint, contains('500 g'));
        expect(parts.first.line.hint, contains('5,000'));
      },
    );

    test('unpriced stock adds quantity once and keeps the cost', () async {
      final store = await repo.createStore(
        name: 'Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      final rice = await repo.upsertProduct(
        storeId: store.id,
        name: 'Rice',
        unit: MeasureUnit.weight,
        sellingPricePaise: 6000,
        costPricePaise: 5000,
      );
      Future<void> save() => repo.receiveStock(
        storeId: store.id,
        idempotencyKey: 'doc-abc-1',
        supplierName: 'Mahendra',
        unpriced: [UnpricedStockInput(productId: rice.id, baseQuantity: 5000)],
      );
      await save();
      await save();
      await repo.addProductAlias(rice.id, 'ચોખા');

      final saved = (await repo.getProducts(storeId: store.id)).single;
      expect(saved.stockBaseQty, 5000);
      expect(saved.costPricePaise, 5000);
      expect(saved.aliases, 'ચોખા');
      expect(
        await repo.wasStockImported(storeId: store.id, keyPrefix: 'doc-abc'),
        isTrue,
      );
    });

    test('a reversed bill is reported as cancelled, not as a sale', () async {
      final store = await repo.createStore(
        name: 'Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      final saved = await repo.saveBill(
        storeId: store.id,
        idempotencyKey: 'b1',
        paymentMode: 'cash',
        items: [
          const BillItemInput(
            productId: null,
            productName: 'Poha',
            unit: MeasureUnit.weight,
            baseQuantity: 500,
            unitPricePaise: 8000,
          ),
        ],
      );
      await repo.reverseBill(saved.bill.id);

      final report = await loadDayReport(db, repo, storeId: store.id);
      expect(report.billCount, 0);
      expect(report.cancelledBills, 1);
      expect(report.totalSalesPaise, 0);
      expect(report.itemsSold, isEmpty);
      expect(buildSummaryScript(report, 'en'), contains('1 bill was'));
      expect(buildSummaryScript(report, 'hi'), contains('1 बिल रद्द हुआ'));
      expect(buildSummaryScript(report, 'gu'), contains('1 બિલ રદ થયું'));
    });

    test(
      'guessMapping skips title banners and infers columns from content',
      () {
        final bannerCsv = [
          ['KIRANA STORE OPENING STOCK', ''],
          ['Item Name', 'Qty', 'Unit', 'Cost Price', 'Selling Price'],
          ['Rice', '50', 'kg', '45', '60'],
          ['Sugar', '20', 'kg', '40', '48'],
        ];
        final m = guessMapping(bannerCsv)!;
        expect(m.headerRow, 1);
        expect(m.name, 0);
        expect(m.quantity, 1);
        expect(m.unit, 2);
        expect(m.rate, 3);
        expect(m.sellingPrice, 4);
        final doc = documentFromTable(bannerCsv, m);
        expect(doc.lines.first.sellingPricePaise, 6000);
        expect(doc.lines.first.ratePaise, 4500);

        // No familiar header words at all — infer via cell types & qty × rate = amt
        final unlabeled = [
          ['S.No', 'Col A', 'Col B', 'Col C', 'Col D'],
          ['1', 'Poha', '5', '60', '300'],
          ['2', 'Rava', '10', '40', '400'],
          ['3', 'Sugar', '2', '45', '90'],
        ];
        final inferred = guessMapping(unlabeled)!;
        expect(inferred.name, 1);
        expect(inferred.quantity, 2);
        expect(inferred.rate, 3);
        expect(inferred.amount, 4);
      },
    );

    test(
      'product can be saved without selling price and filled later',
      () async {
        final store = await repo.createStore(
          name: 'Shop',
          category: 'kirana',
          seedStarterItems: false,
        );
        final p = await repo.upsertProduct(
          storeId: store.id,
          name: 'Poha',
          unit: MeasureUnit.weight,
          sellingPricePaise: 0,
        );
        expect(p.sellingPricePaise, 0);
        await repo.setProductSellingPriceIfUnset(p.id, 6500);
        final updated = (await repo.getProducts(storeId: store.id)).single;
        expect(updated.sellingPricePaise, 6500);
        // Must not overwrite an already-set price.
        await repo.setProductSellingPriceIfUnset(p.id, 9900);
        final kept = (await repo.getProducts(storeId: store.id)).single;
        expect(kept.sellingPricePaise, 6500);
      },
    );

    test(
      'guessMapping skips title banners and infers columns from content',
      () {
        final bannerCsv = [
          ['KIRANA STORE OPENING STOCK', ''],
          ['Item Name', 'Qty', 'Unit', 'Cost Price', 'Selling Price'],
          ['Rice', '50', 'kg', '45', '60'],
          ['Sugar', '20', 'kg', '40', '48'],
        ];
        final m = guessMapping(bannerCsv)!;
        expect(m.headerRow, 1);
        expect(m.name, 0);
        expect(m.quantity, 1);
        expect(m.unit, 2);
        expect(m.rate, 3);
        expect(m.sellingPrice, 4);
        final doc = documentFromTable(bannerCsv, m);
        expect(doc.lines.first.sellingPricePaise, 6000);
        expect(doc.lines.first.ratePaise, 4500);

        // No familiar header words at all — infer via cell types & qty × rate = amt
        final unlabeled = [
          ['S.No', 'Col A', 'Col B', 'Col C', 'Col D'],
          ['1', 'Poha', '5', '60', '300'],
          ['2', 'Rava', '10', '40', '400'],
          ['3', 'Sugar', '2', '45', '90'],
        ];
        final inferred = guessMapping(unlabeled)!;
        expect(inferred.name, 1);
        expect(inferred.quantity, 2);
        expect(inferred.rate, 3);
        expect(inferred.amount, 4);
      },
    );

    test(
      'product can be saved without selling price and filled later',
      () async {
        final store = await repo.createStore(
          name: 'Shop',
          category: 'kirana',
          seedStarterItems: false,
        );
        final p = await repo.upsertProduct(
          storeId: store.id,
          name: 'Poha',
          unit: MeasureUnit.weight,
          sellingPricePaise: 0,
        );
        expect(p.sellingPricePaise, 0);
        await repo.setProductSellingPriceIfUnset(p.id, 6500);
        final updated = (await repo.getProducts(storeId: store.id)).single;
        expect(updated.sellingPricePaise, 6500);
        // Must not overwrite an already-set price.
        await repo.setProductSellingPriceIfUnset(p.id, 9900);
        final kept = (await repo.getProducts(storeId: store.id)).single;
        expect(kept.sellingPricePaise, 6500);
      },
    );

    test(
      'saveBillingSellingPrice creates or fills missing price without overwriting',
      () async {
        final store = await repo.createStore(
          name: 'Shop',
          category: 'kirana',
          seedStarterItems: false,
        );
        final createdId = await repo.saveBillingSellingPrice(
          storeId: store.id,
          name: 'Tata sampann tur dal',
          unit: MeasureUnit.weight,
          sellingPricePaise: 14500,
        );
        expect(createdId, isNotNull);
        final saved = (await repo.getProducts(storeId: store.id)).single;
        expect(saved.sellingPricePaise, 14500);

        // Existing non-zero price is preserved even if called with a new price.
        final sameId = await repo.saveBillingSellingPrice(
          storeId: store.id,
          name: 'tata sampann tur dal',
          unit: MeasureUnit.weight,
          sellingPricePaise: 19900,
        );
        expect(sameId, createdId);
        final kept = (await repo.getProducts(storeId: store.id)).single;
        expect(kept.sellingPricePaise, 14500);
      },
    );

    test('saveBillingSellingPrice creates or fills missing price without overwriting', () async {
      final store = await repo.createStore(
        name: 'Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      final createdId = await repo.saveBillingSellingPrice(
        storeId: store.id,
        name: 'Tata sampann tur dal',
        unit: MeasureUnit.weight,
        sellingPricePaise: 14500,
      );
      expect(createdId, isNotNull);
      final saved = (await repo.getProducts(storeId: store.id)).single;
      expect(saved.sellingPricePaise, 14500);

      // Existing non-zero price is preserved even if called with a new price.
      final sameId = await repo.saveBillingSellingPrice(
        storeId: store.id,
        name: 'tata sampann tur dal',
        unit: MeasureUnit.weight,
        sellingPricePaise: 19900,
      );
      expect(sameId, createdId);
      final kept = (await repo.getProducts(storeId: store.id)).single;
      expect(kept.sellingPricePaise, 14500);
    });

    test(
      'summary audio caches persistently and refreshes on data change',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'tijori_tts_test',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        var calls = 0;
        final client = MockClient((req) async {
          calls++;
          return http.Response(
            jsonEncode({
              'audios': [
                base64Encode([1, 2, 3, calls]),
              ],
            }),
            200,
          );
        });
        final speaker = SarvamSummarySpeaker(
          apiKey: 'test-key',
          client: client,
          cacheDirectoryProvider: () async => tempDir,
        );
        try {
          final r1 = await speaker.prepareAudio(
            'Namaste!',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v1',
          );
          expect(r1.fromCache, isFalse);
          expect(calls, 1);

          // Same store + date + dataVersion -> instant cache hit, 0 API calls.
          final r2 = await speaker.prepareAudio(
            'Namaste!',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v1',
          );
          expect(r2.fromCache, isTrue);
          expect(calls, 1);

          // Data changed -> regenerates once and cleans up stale cache file.
          final r3 = await speaker.prepareAudio(
            'Namaste! Updated.',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v2',
          );
          expect(r3.fromCache, isFalse);
          expect(calls, 2);
          final files = tempDir.listSync().whereType<File>().toList();
          expect(files.length, 1);
        } finally {
          speaker.dispose();
        }
      },
    );

    test(
      'saveBillingSellingPrice creates or fills missing price without overwriting',
      () async {
        final store = await repo.createStore(
          name: 'Shop',
          category: 'kirana',
          seedStarterItems: false,
        );
        final createdId = await repo.saveBillingSellingPrice(
          storeId: store.id,
          name: 'Tata sampann tur dal',
          unit: MeasureUnit.weight,
          sellingPricePaise: 14500,
        );
        expect(createdId, isNotNull);
        final saved = (await repo.getProducts(storeId: store.id)).single;
        expect(saved.sellingPricePaise, 14500);

        // Existing non-zero price is preserved even if called with a new price.
        final sameId = await repo.saveBillingSellingPrice(
          storeId: store.id,
          name: 'tata sampann tur dal',
          unit: MeasureUnit.weight,
          sellingPricePaise: 19900,
        );
        expect(sameId, createdId);
        final kept = (await repo.getProducts(storeId: store.id)).single;
        expect(kept.sellingPricePaise, 14500);
      },
    );

    test('saveBillingSellingPrice creates or fills missing price without overwriting', () async {
      final store = await repo.createStore(
        name: 'Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      final createdId = await repo.saveBillingSellingPrice(
        storeId: store.id,
        name: 'Tata sampann tur dal',
        unit: MeasureUnit.weight,
        sellingPricePaise: 14500,
      );
      expect(createdId, isNotNull);
      final saved = (await repo.getProducts(storeId: store.id)).single;
      expect(saved.sellingPricePaise, 14500);

      // Existing non-zero price is preserved even if called with a new price.
      final sameId = await repo.saveBillingSellingPrice(
        storeId: store.id,
        name: 'tata sampann tur dal',
        unit: MeasureUnit.weight,
        sellingPricePaise: 19900,
      );
      expect(sameId, createdId);
      final kept = (await repo.getProducts(storeId: store.id)).single;
      expect(kept.sellingPricePaise, 14500);
    });

    test(
      'summary audio caches persistently and refreshes on data change',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'tijori_tts_test',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        var calls = 0;
        final client = MockClient((req) async {
          calls++;
          return http.Response(
            jsonEncode({
              'audios': [
                base64Encode([1, 2, 3, calls]),
              ],
            }),
            200,
          );
        });
        final speaker = SarvamSummarySpeaker(
          apiKey: 'test-key',
          client: client,
          cacheDirectoryProvider: () async => tempDir,
        );
        try {
          final r1 = await speaker.prepareAudio(
            'Namaste!',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v1',
          );
          expect(r1.fromCache, isFalse);
          expect(calls, 1);

          // Same store + date + dataVersion -> instant cache hit, 0 API calls.
          final r2 = await speaker.prepareAudio(
            'Namaste!',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v1',
          );
          expect(r2.fromCache, isTrue);
          expect(calls, 1);

          // Switching language with NO data change keeps BOTH languages cached.
          final hi = await speaker.prepareAudio(
            'नमस्ते जी!',
            languageCode: 'hi-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v1',
          );
          expect(hi.fromCache, isFalse);
          expect(calls, 2);

          final enAgain = await speaker.prepareAudio(
            'Namaste!',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v1',
          );
          expect(enAgain.fromCache, isTrue);
          expect(calls, 2);

          // Data changed -> regenerates once and cleans up ALL stale language files.
          final r3 = await speaker.prepareAudio(
            'Namaste! Updated.',
            languageCode: 'en-IN',
            cacheScope: 'store-1',
            dataVersion: '2026-12-26|v2',
          );
          expect(r3.fromCache, isFalse);
          expect(calls, 3);
          final files = tempDir.listSync().whereType<File>().toList();
          expect(files.length, 1);
        } finally {
          speaker.dispose();
        }
      },
    );

    test('long lists are counted, and long scripts split', () {
      expect(
        chunkForSpeech('word ' * 1000).every((c) => c.length <= 2400),
        true,
      );
    });
  });
}
