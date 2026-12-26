import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/hisaab/day_report.dart';
import 'package:tijori/core/stock/product_matcher.dart';
import 'package:tijori/core/stock/quantity_resolver.dart';
import 'package:tijori/core/stock/scanned_document.dart';
import 'package:tijori/core/stock/table_import.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/repositories/day_report_repository.dart';
import 'package:tijori/data/repositories/shop_repository.dart';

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
  });

  group('saving and summary', () {
    late AppDatabase db;
    late ShopRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = ShopRepository(db);
    });
    tearDown(() => db.close());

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
        unpriced: [
          UnpricedStockInput(productId: rice.id, baseQuantity: 5000),
        ],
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
      expect(buildSummaryScript(report, 'en'), contains('1 bills were'));
    });

    test('long lists are counted, and long scripts split', () {
      expect(chunkForSpeech('word ' * 1000).every((c) => c.length <= 2400), true);
    });
  });
}
