import 'package:drift/drift.dart';

import 'app_database.dart';

/// Clearly marked demo seed data aligned with DESIGN.md and Stitch.
///
/// Resettable from Settings / Profile. Contains zero real customer data.
abstract final class SeedData {
  static const String defaultShopName = 'Shree Ganesh Kirana';
  static const String defaultOwnerName = 'Rameshbhai Patel';
  static const String defaultOwnerPhone = '+91 98765 43210';

  static Future<void> seedIfEmpty(AppDatabase db) async {
    final existingSettings = await db.select(db.shopSettings).getSingleOrNull();
    if (existingSettings != null) return;
    await resetAndSeed(db, markOnboardingDone: false);
  }

  /// Clears all tables and loads fresh demo seed data for Store #1 (Kirana).
  static Future<void> resetAndSeed(
    AppDatabase db, {
    bool markOnboardingDone = true,
    bool markAuthenticated = false,
  }) async {
    final now = DateTime.now();
    await db.transaction(() async {
      await db.delete(db.khataEntries).go();
      await db.delete(db.stockEntryItems).go();
      await db.delete(db.stockEntries).go();
      await db.delete(db.billItems).go();
      await db.delete(db.bills).go();
      await db.delete(db.expenses).go();
      await db.delete(db.customers).go();
      await db.delete(db.products).go();
      await db.delete(db.stores).go();
      await db.delete(db.shopSettings).go();

      final storeId = await db
          .into(db.stores)
          .insert(
            StoresCompanion.insert(
              name: defaultShopName,
              category: const Value('kirana'),
              area: const Value('Ahmedabad'),
              isDemo: const Value(true),
              createdAt: now,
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

      final aataId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: 'Aata',
              aliases: const Value('atta,wheat,flour,aato,आटा,લોટ'),
              unitKey: 'weight',
              sellingPricePaise: 4200,
              costPricePaise: const Value(3800),
              stockBaseQty: const Value(38000),
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      final toorDalId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: 'Toor dal',
              aliases: const Value('toor,dal,daal,tur,arhar,तुअर,दाल,તુવેર'),
              unitKey: 'weight',
              sellingPricePaise: 14000,
              costPricePaise: const Value(12800),
              stockBaseQty: const Value(24000),
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: 'Jeera',
              aliases: const Value('jira,cumin,जीरा,જીરું'),
              unitKey: 'weight',
              sellingPricePaise: 36000,
              costPricePaise: const Value(null),
              stockBaseQty: const Value(6000),
              lowStockThresholdBaseQty: const Value(2000),
              isDemo: const Value(true),
            ),
          );
      final cheeniId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: 'Cheeni',
              aliases: const Value('sugar,shakkar,chini,चीनी,ખાંડ'),
              unitKey: 'weight',
              sellingPricePaise: 4500,
              costPricePaise: const Value(4100),
              stockBaseQty: const Value(4000),
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      final telId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: 'Tel',
              aliases: const Value('oil,cooking oil,tail,तेल,તેલ'),
              unitKey: 'volume',
              sellingPricePaise: 15500,
              costPricePaise: const Value(14800),
              stockBaseQty: const Value(3000),
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: 'Moong dal',
              aliases: const Value('moong,mung,मूंग,મગ'),
              unitKey: 'weight',
              sellingPricePaise: 11000,
              costPricePaise: const Value(null),
              stockBaseQty: const Value(18000),
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );

      final rameshId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              storeId: Value(storeId),
              name: 'Ramesh Patel',
              balanceDuePaise: const Value(124000),
              isDemo: const Value(true),
            ),
          );
      final meenaId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              storeId: Value(storeId),
              name: 'Meena Shah',
              balanceDuePaise: const Value(56000),
              isDemo: const Value(true),
            ),
          );
      final iqbalId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              storeId: Value(storeId),
              name: 'Iqbal bhai',
              balanceDuePaise: const Value(210000),
              isDemo: const Value(true),
            ),
          );

      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              storeId: Value(storeId),
              idempotencyKey: 'demo-khata-ramesh',
              customerId: rameshId,
              entryType: 'udhaar',
              amountDeltaPaise: 124000,
              note: const Value('Opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(days: 2)),
            ),
          );
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              storeId: Value(storeId),
              idempotencyKey: 'demo-khata-meena',
              customerId: meenaId,
              entryType: 'udhaar',
              amountDeltaPaise: 56000,
              note: const Value('Opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(days: 1)),
            ),
          );
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              storeId: Value(storeId),
              idempotencyKey: 'demo-khata-iqbal',
              customerId: iqbalId,
              entryType: 'udhaar',
              amountDeltaPaise: 210000,
              note: const Value('Opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 3)),
            ),
          );

      final cashBill = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              storeId: Value(storeId),
              idempotencyKey: 'demo-bill-cash-1',
              billNumber: 'T-001',
              status: const Value('completed'),
              paymentMode: 'cash',
              totalPaise: 1120000,
              cashReceivedPaise: const Value(1120000),
              changePaise: const Value(0),
              notes: const Value('Demo morning cash sales'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 4)),
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: cashBill,
              productId: Value(toorDalId),
              productNameSnapshot: 'Toor dal',
              unitKey: 'weight',
              baseQuantity: 80000,
              unitPricePaiseSnapshot: 14000,
              costPricePaiseSnapshot: const Value(12800),
              lineTotalPaise: 1120000,
            ),
          );

      final upiBill = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              storeId: Value(storeId),
              idempotencyKey: 'demo-bill-upi-1',
              billNumber: 'T-002',
              status: const Value('completed'),
              paymentMode: 'upi',
              totalPaise: 485000,
              notes: const Value('Demo UPI sales'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 2)),
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: upiBill,
              productId: Value(aataId),
              productNameSnapshot: 'Aata',
              unitKey: 'weight',
              baseQuantity: 100000,
              unitPricePaiseSnapshot: 4200,
              costPricePaiseSnapshot: const Value(3800),
              lineTotalPaise: 420000,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: upiBill,
              productId: Value(cheeniId),
              productNameSnapshot: 'Cheeni',
              unitKey: 'weight',
              baseQuantity: 10000,
              unitPricePaiseSnapshot: 4500,
              costPricePaiseSnapshot: const Value(4100),
              lineTotalPaise: 45000,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: upiBill,
              productId: Value(telId),
              productNameSnapshot: 'Tel',
              unitKey: 'volume',
              baseQuantity: 1290,
              unitPricePaiseSnapshot: 15500,
              costPricePaiseSnapshot: const Value(14800),
              lineTotalPaise: 20000,
            ),
          );

      final udhaarBill = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              storeId: Value(storeId),
              idempotencyKey: 'demo-bill-udhaar-1',
              billNumber: 'T-003',
              status: const Value('completed'),
              paymentMode: 'udhaar',
              customerId: Value(iqbalId),
              totalPaise: 240000,
              notes: const Value('Demo udhaar sale'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 1)),
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: udhaarBill,
              productId: Value(toorDalId),
              productNameSnapshot: 'Toor dal',
              unitKey: 'weight',
              baseQuantity: 10000,
              unitPricePaiseSnapshot: 14000,
              costPricePaiseSnapshot: const Value(12800),
              lineTotalPaise: 140000,
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: udhaarBill,
              productId: Value(telId),
              productNameSnapshot: 'Tel',
              unitKey: 'volume',
              baseQuantity: 6452,
              unitPricePaiseSnapshot: 15500,
              costPricePaiseSnapshot: const Value(14800),
              lineTotalPaise: 100000,
            ),
          );

      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              storeId: Value(storeId),
              title: 'Transport / Tempo',
              category: const Value('Delivery'),
              amountPaise: 75000,
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 3)),
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              storeId: Value(storeId),
              title: 'Chai & snacks',
              category: const Value('Shop'),
              amountPaise: 15000,
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 2)),
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              storeId: Value(storeId),
              title: 'Carry bags',
              category: const Value('Packaging'),
              amountPaise: 35000,
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 1)),
            ),
          );
    });
  }

  /// Optional starter demo items when registering a new store by category.
  static Future<void> seedStarterProductsForStore(
    AppDatabase db, {
    required int storeId,
    required String category,
  }) async {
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

    for (final s in starters) {
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              storeId: Value(storeId),
              name: s.$1,
              aliases: Value(s.$2),
              unitKey: s.$3,
              sellingPricePaise: s.$4,
              costPricePaise: Value(s.$5),
              stockBaseQty: Value(s.$6),
              lowStockThresholdBaseQty: Value(s.$7),
              isDemo: const Value(true),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }
}
