import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/database/seed_data.dart';
import 'package:tijori/data/repositories/shop_repository.dart';

void main() {
  late AppDatabase db;
  late ShopRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await SeedData.resetAndSeed(db, markOnboardingDone: true);
    repo = ShopRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'saves 5-item bill atomically, drops stock, prevents duplicate save',
    () async {
      final products = await repo.getProducts();
      Product byName(String name) => products.firstWhere((p) => p.name == name);

      final items = [
        BillItemInput(
          productId: byName('Aata').id,
          productName: 'Aata',
          unit: MeasureUnit.weight,
          baseQuantity: 3000,
          unitPricePaise: 4200,
        ),
        BillItemInput(
          productId: byName('Toor dal').id,
          productName: 'Toor dal',
          unit: MeasureUnit.weight,
          baseQuantity: 4000,
          unitPricePaise: 14000,
        ),
        BillItemInput(
          productId: byName('Jeera').id,
          productName: 'Jeera',
          unit: MeasureUnit.weight,
          baseQuantity: 500,
          unitPricePaise: 36000,
        ),
        BillItemInput(
          productId: byName('Cheeni').id,
          productName: 'Cheeni',
          unit: MeasureUnit.weight,
          baseQuantity: 2000,
          unitPricePaise: 4500,
        ),
        BillItemInput(
          productId: byName('Tel').id,
          productName: 'Tel',
          unit: MeasureUnit.volume,
          baseQuantity: 1000,
          unitPricePaise: 15500,
        ),
      ];

      final first = await repo.saveBill(
        idempotencyKey: 'idem-1111',
        items: items,
        paymentMode: 'cash',
        cashReceivedPaise: 120000,
      );
      expect(first.wasDuplicate, isFalse);
      expect(first.bill.totalPaise, 111100);
      expect(first.bill.changePaise, 8900);

      // Retry with same idempotencyKey must NOT deduct stock twice!
      final duplicate = await repo.saveBill(
        idempotencyKey: 'idem-1111',
        items: items,
        paymentMode: 'cash',
        cashReceivedPaise: 120000,
      );
      expect(duplicate.wasDuplicate, isTrue);
      expect(duplicate.bill.id, first.bill.id);

      final after = await repo.getProducts();
      int stockOf(String name) =>
          after.firstWhere((p) => p.name == name).stockBaseQty;
      expect(stockOf('Aata'), 35000);
      expect(stockOf('Toor dal'), 20000);
      expect(stockOf('Jeera'), 5500);
      expect(stockOf('Cheeni'), 2000);
      expect(stockOf('Tel'), 2000);

      // Reversal restores stock instead of deleting original.
      final rev = await repo.reverseBill(first.bill.id);
      expect(rev.bill.status, 'reversal');
      expect(rev.bill.totalPaise, -111100);
      final restored = await repo.getProducts();
      expect(restored.firstWhere((p) => p.name == 'Aata').stockBaseQty, 38000);
    },
  );

  test('udhaar bill updates customer balance and marks profit as estimate when cost missing', () async {
    final products = await repo.getProducts();
    final customers = await repo.getCustomers();
    final jeera = products.firstWhere((p) => p.name == 'Jeera');
    final ramesh = customers.firstWhere((c) => c.name == 'Ramesh Patel');

    await repo.saveBill(
      idempotencyKey: 'idem-udhaar-1',
      items: [
        BillItemInput(
          productId: jeera.id,
          productName: jeera.name,
          unit: MeasureUnit.weight,
          baseQuantity: 500,
          unitPricePaise: jeera.sellingPricePaise,
        ),
      ],
      paymentMode: 'udhaar',
      customerId: ramesh.id,
    );

    final updatedRamesh = (await repo.getCustomers()).firstWhere(
      (c) => c.id == ramesh.id,
    );
    expect(updatedRamesh.balanceDuePaise, 124000 + 18000);

    final hisaab = await repo.getDailyHisaab();
    expect(hisaab.isProfitEstimate, isTrue);
  });

  test('replaceBill reverses original and updates stock atomically', () async {
    final products = await repo.getProducts();
    final aata = products.firstWhere((p) => p.name == 'Aata');

    final orig = await repo.saveBill(
      idempotencyKey: 'idem-replace-1',
      items: [
        BillItemInput(
          productId: aata.id,
          productName: aata.name,
          unit: MeasureUnit.weight,
          baseQuantity: 2000,
          unitPricePaise: 4200,
        ),
      ],
      paymentMode: 'cash',
    );
    expect(
      (await repo.getProducts())
          .firstWhere((p) => p.name == 'Aata')
          .stockBaseQty,
      36000,
    );

    final updated = await repo.replaceBill(
      originalBillId: orig.bill.id,
      paymentMode: 'upi',
      items: [
        BillItemInput(
          productId: aata.id,
          productName: aata.name,
          unit: MeasureUnit.weight,
          baseQuantity: 5000,
          unitPricePaise: 4200,
        ),
      ],
    );
    expect(updated.bill.paymentMode, 'upi');
    expect(updated.bill.totalPaise, 21000);
    // 38 kg - 5 kg = 33 kg (original 2 kg restored cleanly!)
    expect(
      (await repo.getProducts())
          .firstWhere((p) => p.name == 'Aata')
          .stockBaseQty,
      33000,
    );
  });

  test('multi-store isolates data and fuzzy matches customers', () async {
    final matched = await repo.findOrCreateCustomer(name: 'Ramesh');
    expect(matched.name, 'Ramesh Patel');

    final stationery = await repo.createStore(
      name: 'Ganesh Stationery',
      category: 'stationery',
      area: 'Surat',
      seedStarterItems: true,
      activate: true,
    );

    final stProducts = await repo.getProducts(storeId: stationery.id);
    expect(stProducts.any((p) => p.name == 'Notebook'), isTrue);
    expect(stProducts.any((p) => p.name == 'Aata'), isFalse);

    final stCustomers = await repo.getCustomers(storeId: stationery.id);
    expect(stCustomers, isEmpty);

    final stHisaab = await repo.getDailyHisaab(storeId: stationery.id);
    expect(stHisaab.totalSalesPaise, 0);

    // Kirana store remains untouched.
    final kiranaStore = (await repo.getStores()).firstWhere(
      (s) => s.name == SeedData.defaultShopName,
    );
    final kiranaHisaab = await repo.getDailyHisaab(storeId: kiranaStore.id);
    expect(kiranaHisaab.totalSalesPaise, 1845000);
  });
}
