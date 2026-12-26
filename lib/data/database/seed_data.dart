import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

/// Clearly marked demo seed data aligned with DESIGN.md and Stitch.
///
/// Resettable from Settings / Profile. Contains zero real customer data.
abstract final class SeedData {
  static const String defaultShopName = 'Shree Ganesh Kirana';
  static const String defaultOwnerName = 'Rameshbhai Patel';
  static const String defaultOwnerPhone = '+91 98765 43210';

  static const _uuid = Uuid();

  static Future<void> seedIfEmpty(AppDatabase db) async {
    final existingSettings = await db.select(db.shopSettings).getSingleOrNull();
    if (existingSettings != null) return;
    await resetAndSeed(db, markOnboardingDone: false);
  }

  /// Clears all user-scoped tables (used on sign-out / account switch so data
  /// from two accounts never mixes on the same phone).
  static Future<void> clearAllData(AppDatabase db) async {
    await db.transaction(() async {
      await db.delete(db.syncCursors).go();
      await db.delete(db.outbox).go();
      await db.delete(db.khataEntries).go();
      await db.delete(db.stockMovements).go();
      await db.delete(db.stockEntryItems).go();
      await db.delete(db.stockEntries).go();
      await db.delete(db.billItems).go();
      await db.delete(db.bills).go();
      await db.delete(db.expenses).go();
      await db.delete(db.customers).go();
      await db.delete(db.products).go();
      await db.delete(db.stores).go();
    });
  }

  /// Clears all tables and loads fresh demo seed data for Store #1 (Kirana).
  static Future<void> resetAndSeed(
    AppDatabase db, {
    bool markOnboardingDone = true,
    bool markAuthenticated = false,
  }) async {
    final now = DateTime.now().toUtc();
    await db.transaction(() async {
      await db.delete(db.syncCursors).go();
      await db.delete(db.outbox).go();
      await db.delete(db.khataEntries).go();
      await db.delete(db.stockMovements).go();
      await db.delete(db.stockEntryItems).go();
      await db.delete(db.stockEntries).go();
      await db.delete(db.billItems).go();
      await db.delete(db.bills).go();
      await db.delete(db.expenses).go();
      await db.delete(db.customers).go();
      await db.delete(db.products).go();
      await db.delete(db.stores).go();
      await db.delete(db.shopSettings).go();

      final storeId = _uuid.v4();
      await db
          .into(db.stores)
          .insert(
            StoresCompanion.insert(
              id: storeId,
              idempotencyKey: 'demo-store-kirana-1',
              name: defaultShopName,
              category: const Value('kirana'),
              area: const Value('Ahmedabad'),
              isDemo: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db
          .into(db.shopSettings)
          .insert(
            ShopSettingsCompanion.insert(
              id: const Value(1),
              shopName: defaultShopName,
              languageCode: const Value('en'),
              onboardingDone: Value(markOnboardingDone),
              isAuthenticated: Value(markAuthenticated || markOnboardingDone),
              ownerName: const Value(defaultOwnerName),
              ownerPhone: const Value(defaultOwnerPhone),
              activeStoreId: Value(storeId),
              demoMode: const Value(true),
            ),
          );

      Future<String> addProduct({
        required String key,
        required String name,
        required String aliases,
        required String unitKey,
        required int sellingPaise,
        int? costPaise,
        required int stockQty,
        required int lowThreshold,
      }) async {
        final pid = _uuid.v4();
        await db
            .into(db.products)
            .insert(
              ProductsCompanion.insert(
                id: pid,
                storeId: storeId,
                idempotencyKey: key,
                name: name,
                aliases: Value(aliases),
                unitKey: unitKey,
                sellingPricePaise: sellingPaise,
                costPricePaise: Value(costPaise),
                stockBaseQty: Value(stockQty),
                lowStockThresholdBaseQty: Value(lowThreshold),
                isDemo: const Value(true),
                createdAt: now,
                updatedAt: now,
              ),
            );
        if (stockQty != 0) {
          await db
              .into(db.stockMovements)
              .insert(
                StockMovementsCompanion.insert(
                  id: _uuid.v4(),
                  storeId: storeId,
                  productId: pid,
                  idempotencyKey: 'demo-opening-$key',
                  reason: 'opening',
                  deltaBaseQty: stockQty,
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
        return pid;
      }

      final aataId = await addProduct(
        key: 'demo-prod-aata',
        name: 'Aata',
        aliases: 'atta,wheat,flour,aato,आटा,લોટ,ઘઉંનો લોટ',
        unitKey: 'weight',
        sellingPaise: 4200,
        costPaise: 3800,
        stockQty: 38000,
        lowThreshold: 5000,
      );
      final toorDalId = await addProduct(
        key: 'demo-prod-toor-dal',
        name: 'Toor dal',
        aliases: 'toor,tuar,tuvar,tuver,dal,daal,tur,arhar,तुअर,तुवर,तुवर दाल,तुअर दाल,दाल,તુવેર,તુવેર દાળ',
        unitKey: 'weight',
        sellingPaise: 14000,
        costPaise: 12800,
        stockQty: 24000,
        lowThreshold: 5000,
      );
      await addProduct(
        key: 'demo-prod-jeera',
        name: 'Jeera',
        aliases: 'jira,cumin,जीरा,જીરું',
        unitKey: 'weight',
        sellingPaise: 36000,
        costPaise: null,
        stockQty: 6000,
        lowThreshold: 2000,
      );
      final cheeniId = await addProduct(
        key: 'demo-prod-cheeni',
        name: 'Cheeni',
        aliases: 'sugar,shakkar,shakar,chini,चीनी,शक्कर,ખાંડ',
        unitKey: 'weight',
        sellingPaise: 4500,
        costPaise: 4100,
        stockQty: 4000,
        lowThreshold: 5000,
      );
      final telId = await addProduct(
        key: 'demo-prod-tel',
        name: 'Tel',
        aliases: 'oil,cooking oil,groundnut oil,singtel,sing tel,tail,तेल,सींगतेल,सींग तेल,તેલ,સીંગતેલ,સીંગ તેલ',
        unitKey: 'volume',
        sellingPaise: 15500,
        costPaise: 14800,
        stockQty: 3000,
        lowThreshold: 5000,
      );
      await addProduct(
        key: 'demo-prod-moong-dal',
        name: 'Moong dal',
        aliases: 'moong,mung,moong dal,मूंग,मूंग दाल,મગ,મગની દાળ',
        unitKey: 'weight',
        sellingPaise: 11000,
        costPaise: null,
        stockQty: 18000,
        lowThreshold: 5000,
      );

      final rameshId = _uuid.v4();
      final meenaId = _uuid.v4();
      final iqbalId = _uuid.v4();

      await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              id: rameshId,
              storeId: storeId,
              idempotencyKey: 'demo-cust-ramesh',
              name: 'Ramesh Patel',
              balanceDuePaise: const Value(124000),
              isDemo: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              id: meenaId,
              storeId: storeId,
              idempotencyKey: 'demo-cust-meena',
              name: 'Meena Shah',
              balanceDuePaise: const Value(56000),
              isDemo: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              id: iqbalId,
              storeId: storeId,
              idempotencyKey: 'demo-cust-iqbal',
              name: 'Iqbal bhai',
              balanceDuePaise: const Value(210000),
              isDemo: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              idempotencyKey: 'demo-khata-ramesh',
              customerId: rameshId,
              entryType: 'udhaar',
              amountDeltaPaise: 124000,
              note: const Value('Opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(days: 2)),
              updatedAt: now.subtract(const Duration(days: 2)),
            ),
          );
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              idempotencyKey: 'demo-khata-meena',
              customerId: meenaId,
              entryType: 'udhaar',
              amountDeltaPaise: 56000,
              note: const Value('Opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(days: 1)),
              updatedAt: now.subtract(const Duration(days: 1)),
            ),
          );
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              idempotencyKey: 'demo-khata-iqbal',
              customerId: iqbalId,
              entryType: 'udhaar',
              amountDeltaPaise: 210000,
              note: const Value('Opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 3)),
              updatedAt: now.subtract(const Duration(hours: 3)),
            ),
          );

      final cashBillId = _uuid.v4();
      final cashTs = now.subtract(const Duration(hours: 4));
      await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              id: cashBillId,
              storeId: storeId,
              idempotencyKey: 'demo-bill-cash-1',
              billNumber: 'T-001',
              status: const Value('completed'),
              paymentMode: 'cash',
              totalPaise: 1120000,
              cashReceivedPaise: const Value(1120000),
              changePaise: const Value(0),
              notes: const Value('Demo morning cash sales'),
              isDemo: const Value(true),
              createdAt: cashTs,
              updatedAt: cashTs,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              billId: cashBillId,
              productId: Value(toorDalId),
              productNameSnapshot: 'Toor dal',
              unitKey: 'weight',
              baseQuantity: 80000,
              unitPricePaiseSnapshot: 14000,
              costPricePaiseSnapshot: const Value(12800),
              lineTotalPaise: 1120000,
              createdAt: cashTs,
              updatedAt: cashTs,
            ),
          );

      final upiBillId = _uuid.v4();
      final upiTs = now.subtract(const Duration(hours: 2));
      await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              id: upiBillId,
              storeId: storeId,
              idempotencyKey: 'demo-bill-upi-1',
              billNumber: 'T-002',
              status: const Value('completed'),
              paymentMode: 'upi',
              totalPaise: 485000,
              notes: const Value('Demo UPI sales'),
              isDemo: const Value(true),
              createdAt: upiTs,
              updatedAt: upiTs,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              billId: upiBillId,
              productId: Value(aataId),
              productNameSnapshot: 'Aata',
              unitKey: 'weight',
              baseQuantity: 100000,
              unitPricePaiseSnapshot: 4200,
              costPricePaiseSnapshot: const Value(3800),
              lineTotalPaise: 420000,
              createdAt: upiTs,
              updatedAt: upiTs,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              billId: upiBillId,
              productId: Value(cheeniId),
              productNameSnapshot: 'Cheeni',
              unitKey: 'weight',
              baseQuantity: 10000,
              unitPricePaiseSnapshot: 4500,
              costPricePaiseSnapshot: const Value(4100),
              lineTotalPaise: 45000,
              createdAt: upiTs,
              updatedAt: upiTs,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              billId: upiBillId,
              productId: Value(telId),
              productNameSnapshot: 'Tel',
              unitKey: 'volume',
              baseQuantity: 1290,
              unitPricePaiseSnapshot: 15500,
              costPricePaiseSnapshot: const Value(14800),
              lineTotalPaise: 20000,
              createdAt: upiTs,
              updatedAt: upiTs,
            ),
          );

      final udhaarBillId = _uuid.v4();
      final udhaarTs = now.subtract(const Duration(hours: 1));
      await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              id: udhaarBillId,
              storeId: storeId,
              idempotencyKey: 'demo-bill-udhaar-1',
              billNumber: 'T-003',
              status: const Value('completed'),
              paymentMode: 'udhaar',
              customerId: Value(iqbalId),
              totalPaise: 240000,
              notes: const Value('Demo udhaar sale'),
              isDemo: const Value(true),
              createdAt: udhaarTs,
              updatedAt: udhaarTs,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              billId: udhaarBillId,
              productId: Value(toorDalId),
              productNameSnapshot: 'Toor dal',
              unitKey: 'weight',
              baseQuantity: 10000,
              unitPricePaiseSnapshot: 14000,
              costPricePaiseSnapshot: const Value(12800),
              lineTotalPaise: 140000,
              createdAt: udhaarTs,
              updatedAt: udhaarTs,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              billId: udhaarBillId,
              productId: Value(telId),
              productNameSnapshot: 'Tel',
              unitKey: 'volume',
              baseQuantity: 6452,
              unitPricePaiseSnapshot: 15500,
              costPricePaiseSnapshot: const Value(14800),
              lineTotalPaise: 100000,
              createdAt: udhaarTs,
              updatedAt: udhaarTs,
            ),
          );

      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              idempotencyKey: 'demo-exp-tempo',
              title: 'Transport / Tempo',
              category: const Value('Delivery'),
              amountPaise: 75000,
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 3)),
              updatedAt: now.subtract(const Duration(hours: 3)),
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              idempotencyKey: 'demo-exp-chai',
              title: 'Chai & snacks',
              category: const Value('Shop'),
              amountPaise: 15000,
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 2)),
              updatedAt: now.subtract(const Duration(hours: 2)),
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: _uuid.v4(),
              storeId: storeId,
              idempotencyKey: 'demo-exp-bags',
              title: 'Carry bags',
              category: const Value('Packaging'),
              amountPaise: 35000,
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 1)),
              updatedAt: now.subtract(const Duration(hours: 1)),
            ),
          );
    });
  }

  /// Optional starter items when registering a new store by category.
  /// Returns the inserted products & opening movements so callers can queue
  /// them into `outbox` inside the same transaction for real (non-demo) stores.
  static Future<List<({Product product, StockMovement? openingMovement})>>
  seedStarterProductsForStore(
    AppDatabase db, {
    required String storeId,
    required String category,
    bool isDemo = true,
  }) async {
    final now = DateTime.now().toUtc();
    final starters = switch (category) {
      'stationery' => const [
        ('Notebook', 'copy,register,book', 'count', 5000, 3800, 40, 10),
        ('Ball pen', 'pen,blue pen', 'count', 1000, 600, 80, 15),
        ('Pencil box', 'pencil,compass box', 'count', 8500, 6500, 18, 5),
        ('A4 paper', 'sheet,paper rim', 'count', 26000, 22000, 4, 5),
        ('Glue stick', 'fevicol,gum', 'count', 3500, 2400, 3, 5),
      ],
      'medical' => const [
        ('Bandage roll', 'bandage,patti', 'count', 3000, 2000, 25, 8),
        ('ORS packet', 'ors,electral', 'count', 2200, 1600, 30, 10),
        ('Cotton pack', 'cotton,rui', 'count', 4500, 3200, 4, 5),
      ],
      'general' => const [
        ('Soap bar', 'soap,sabun', 'count', 3800, 3000, 30, 8),
        ('Toothpaste', 'paste,colgate', 'count', 6500, 5200, 4, 6),
        (
          'Detergent',
          'surf,washing powder',
          'weight',
          12000,
          9800,
          12000,
          3000,
        ),
      ],
      _ => const [
        ('Aata', 'atta,wheat,flour', 'weight', 4200, 3800, 20000, 5000),
        ('Cheeni', 'sugar,chini', 'weight', 4500, 4100, 4000, 5000),
        ('Tel', 'oil,tail', 'volume', 15500, 14800, 3000, 5000),
      ],
    };

    final created = <({Product product, StockMovement? openingMovement})>[];
    for (final s in starters) {
      final pid = _uuid.v4();
      final slug = s.$1.toLowerCase().replaceAll(' ', '-');
      final inserted = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              id: pid,
              storeId: storeId,
              idempotencyKey: 'starter-$storeId-$slug',
              name: s.$1,
              aliases: Value(s.$2),
              unitKey: s.$3,
              sellingPricePaise: s.$4,
              costPricePaise: Value(s.$5),
              stockBaseQty: Value(s.$6),
              lowStockThresholdBaseQty: Value(s.$7),
              isDemo: Value(isDemo),
              createdAt: now,
              updatedAt: now,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      if (inserted <= 0) continue;

      StockMovement? opening;
      if (s.$6 != 0) {
        final mid = _uuid.v4();
        await db
            .into(db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                id: mid,
                storeId: storeId,
                productId: pid,
                idempotencyKey: 'starter-opening-$storeId-$slug',
                reason: 'opening',
                deltaBaseQty: s.$6,
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        opening = await (db.select(
          db.stockMovements,
        )..where((t) => t.id.equals(mid))).getSingleOrNull();
      }
      final product = await (db.select(
        db.products,
      )..where((t) => t.id.equals(pid))).getSingle();
      created.add((product: product, openingMovement: opening));
    }
    return created;
  }
}
