import 'package:drift/drift.dart';

import 'app_database.dart';

/// Clearly marked demo seed data aligned with DESIGN.md, Stitch, and the prompt.
///
/// Resettable from Settings. Contains zero real customer data.
abstract final class SeedData {
  static const String defaultShopName = 'Shree Ganesh Kirana';

  static Future<void> seedIfEmpty(AppDatabase db) async {
    final existingSettings = await db.select(db.shopSettings).getSingleOrNull();
    if (existingSettings != null) return;
    await resetAndSeed(db, markOnboardingDone: false);
  }

  /// Clears all tables and loads fresh demo seed data in a single transaction.
  static Future<void> resetAndSeed(
    AppDatabase db, {
    bool markOnboardingDone = true,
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
      await db.delete(db.shopSettings).go();

      await db
          .into(db.shopSettings)
          .insert(
            ShopSettingsCompanion.insert(
              id: const Value(1),
              shopName: defaultShopName,
              languageCode: const Value('en'),
              onboardingDone: Value(markOnboardingDone),
              demoMode: const Value(true),
            ),
          );

      // Products from prompt + Stitch Stock & New Stock screens.
      // Note: Jeera and Moong dal intentionally have null costPricePaise so
      // profit is accurately labeled as an estimate when costs are missing.
      final aataId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              name: 'Aata',
              aliases: const Value('atta,wheat,flour,aato,आटा,લોટ'),
              unitKey: 'weight',
              sellingPricePaise: 4200, // ₹42/kg
              costPricePaise: const Value(3800), // ₹38/kg (Supplier Bill #418)
              stockBaseQty: const Value(38000), // 38 kg
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      final toorDalId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              name: 'Toor dal',
              aliases: const Value('toor,dal,daal,tur,arhar,तुअर,दाल,તુવેર'),
              unitKey: 'weight',
              sellingPricePaise: 14000, // ₹140/kg
              costPricePaise: const Value(12800), // ₹128/kg
              stockBaseQty: const Value(24000), // 24 kg
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              name: 'Jeera',
              aliases: const Value('jira,cumin,जीरा,જીરું'),
              unitKey: 'weight',
              sellingPricePaise: 36000, // ₹360/kg
              costPricePaise: const Value(null), // Missing cost -> estimate
              stockBaseQty: const Value(6000), // 6 kg
              lowStockThresholdBaseQty: const Value(2000),
              isDemo: const Value(true),
            ),
          );
      final cheeniId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              name: 'Cheeni',
              aliases: const Value('sugar,shakkar,chini,चीनी,ખાંડ'),
              unitKey: 'weight',
              sellingPricePaise: 4500, // ₹45/kg
              costPricePaise: const Value(4100), // ₹41/kg (Supplier Bill #418)
              stockBaseQty: const Value(4000), // 4 kg (running low)
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      final telId = await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              name: 'Tel',
              aliases: const Value('oil,cooking oil,tail,तेल,તેલ'),
              unitKey: 'volume',
              sellingPricePaise: 15500, // ₹155/L
              costPricePaise: const Value(14800), // ₹148/L (Supplier Bill #418)
              stockBaseQty: const Value(3000), // 3 L (running low)
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              name: 'Moong dal',
              aliases: const Value('moong,mung,मूंग,મગ'),
              unitKey: 'weight',
              sellingPricePaise: 11000, // ₹110/kg
              costPricePaise: const Value(null), // Missing cost -> estimate
              stockBaseQty: const Value(18000), // 18 kg
              lowStockThresholdBaseQty: const Value(5000),
              isDemo: const Value(true),
            ),
          );

      // Customers from Stitch Khata screen (Total due: ₹3,900)
      final rameshId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              name: 'Ramesh Patel',
              phone: const Value(null),
              balanceDuePaise: const Value(124000), // ₹1,240
              isDemo: const Value(true),
            ),
          );
      final meenaId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              name: 'Meena Shah',
              phone: const Value(null),
              balanceDuePaise: const Value(56000), // ₹560
              isDemo: const Value(true),
            ),
          );
      final iqbalId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(
              name: 'Iqbal bhai',
              phone: const Value(null),
              balanceDuePaise: const Value(210000), // ₹2,100
              isDemo: const Value(true),
            ),
          );

      // Opening khata ledger entries matching Stitch balances.
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              idempotencyKey: 'demo-khata-ramesh',
              customerId: rameshId,
              entryType: 'udhaar',
              amountDeltaPaise: 124000,
              note: const Value('Demo opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(days: 2)),
            ),
          );
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              idempotencyKey: 'demo-khata-meena',
              customerId: meenaId,
              entryType: 'udhaar',
              amountDeltaPaise: 56000,
              note: const Value('Demo opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(days: 1)),
            ),
          );
      await db
          .into(db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              idempotencyKey: 'demo-khata-iqbal',
              customerId: iqbalId,
              entryType: 'udhaar',
              amountDeltaPaise: 210000,
              note: const Value('Demo opening balance'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 3)),
            ),
          );

      // Demo today's bills matching Counter & Hisaab (₹18,450 total:
      // Cash ₹11,200, UPI ₹4,850, Udhaar ₹2,400).
      final morningCashBillId = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              idempotencyKey: 'demo-bill-cash-1',
              billNumber: 'T-001',
              status: const Value('completed'),
              paymentMode: 'cash',
              totalPaise: 1120000, // ₹11,200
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
              billId: morningCashBillId,
              productId: Value(toorDalId),
              productNameSnapshot: 'Toor dal',
              unitKey: 'weight',
              baseQuantity: 80000,
              unitPricePaiseSnapshot: 14000,
              costPricePaiseSnapshot: const Value(12800),
              lineTotalPaise: 1120000,
            ),
          );

      final upiBillId = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              idempotencyKey: 'demo-bill-upi-1',
              billNumber: 'T-002',
              status: const Value('completed'),
              paymentMode: 'upi',
              totalPaise: 485000, // ₹4,850
              cashReceivedPaise: const Value(0),
              changePaise: const Value(0),
              notes: const Value('Demo UPI sales'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 2)),
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: upiBillId,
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
              billId: upiBillId,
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
              billId: upiBillId,
              productId: Value(telId),
              productNameSnapshot: 'Tel',
              unitKey: 'volume',
              baseQuantity: 1290,
              unitPricePaiseSnapshot: 15500,
              costPricePaiseSnapshot: const Value(14800),
              lineTotalPaise: 20000,
            ),
          );

      final udhaarBillId = await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              idempotencyKey: 'demo-bill-udhaar-1',
              billNumber: 'T-003',
              status: const Value('completed'),
              paymentMode: 'udhaar',
              customerId: Value(iqbalId),
              totalPaise: 240000, // ₹2,400
              cashReceivedPaise: const Value(0),
              changePaise: const Value(0),
              notes: const Value('Demo udhaar sale'),
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 1)),
            ),
          );
      await db
          .into(db.billItems)
          .insert(
            BillItemsCompanion.insert(
              billId: udhaarBillId,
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
              billId: udhaarBillId,
              productId: Value(telId),
              productNameSnapshot: 'Tel',
              unitKey: 'volume',
              baseQuantity: 6452,
              unitPricePaiseSnapshot: 15500,
              costPricePaiseSnapshot: const Value(14800),
              lineTotalPaise: 100000,
            ),
          );

      // Demo today's expenses totaling ₹1,250 (matches Hisaab screen).
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              title: 'Transport / Tempo',
              category: const Value('Delivery'),
              amountPaise: 75000, // ₹750
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 3)),
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              title: 'Chai & snacks',
              category: const Value('Shop'),
              amountPaise: 15000, // ₹150
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 2)),
            ),
          );
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              title: 'Carry bags',
              category: const Value('Packaging'),
              amountPaise: 35000, // ₹350
              isDemo: const Value(true),
              createdAt: now.subtract(const Duration(hours: 1)),
            ),
          );
    });
  }
}
