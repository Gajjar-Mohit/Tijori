import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_error.dart';
import '../../core/money/money.dart';
import '../../core/units/units.dart';
import '../database/app_database.dart';
import '../database/seed_data.dart';

/// Input line used when saving a bill transactionally.
class BillItemInput {
  const BillItemInput({
    this.productId,
    required this.productName,
    required this.unit,
    required this.baseQuantity,
    required this.unitPricePaise,
    this.costPricePaise,
  });

  final int? productId;
  final String productName;
  final MeasureUnit unit;
  final int baseQuantity;
  final int unitPricePaise;
  final int? costPricePaise;

  int get lineTotalPaise => calculateLinePaise(
    baseQuantity: baseQuantity,
    ratePaise: unitPricePaise,
    unit: unit,
  );
}

/// Input line used when saving incoming stock from a supplier bill.
class StockItemInput {
  const StockItemInput({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.baseQuantity,
    required this.unitCostPaise,
  });

  final int productId;
  final String productName;
  final MeasureUnit unit;
  final int baseQuantity;
  final int unitCostPaise;

  int get lineTotalPaise => calculateLinePaise(
    baseQuantity: baseQuantity,
    ratePaise: unitCostPaise,
    unit: unit,
  );
}

/// Summary returned after saving a bill.
class SavedBillResult {
  const SavedBillResult({
    required this.bill,
    required this.items,
    required this.wasDuplicate,
  });

  final Bill bill;
  final List<BillItem> items;
  final bool wasDuplicate;
}

/// Bill paired with its line items for listing & editing.
class BillWithItems {
  const BillWithItems({required this.bill, required this.items});

  final Bill bill;
  final List<BillItem> items;
}

/// Daily sales, payment breakdown, expenses, and estimated profit.
class DailyHisaab {
  const DailyHisaab({
    required this.totalSalesPaise,
    required this.cashPaise,
    required this.upiPaise,
    required this.udhaarPaise,
    required this.expensesPaise,
    required this.estimatedProfitPaise,
    required this.isProfitEstimate,
    required this.billCount,
    required this.lowStockProducts,
  });

  final int totalSalesPaise;
  final int cashPaise;
  final int upiPaise;
  final int udhaarPaise;
  final int expensesPaise;
  final int estimatedProfitPaise;
  final bool isProfitEstimate;
  final int billCount;
  final List<Product> lowStockProducts;
}

/// Single repository owning all store-scoped transactional Drift reads & writes.
class ShopRepository {
  ShopRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<int> _resolveStoreId(int? storeId) async {
    if (storeId != null) return storeId;
    final settings = await getSettings();
    if (settings?.activeStoreId != null) return settings!.activeStoreId!;
    final stores = await getStores();
    if (stores.isNotEmpty) return stores.first.id;
    return 1;
  }

  // --- Settings & Auth ---

  Stream<ShopSetting?> watchSettings() {
    return (_db.select(
      _db.shopSettings,
    )..where((t) => t.id.equals(1))).watchSingleOrNull();
  }

  Future<ShopSetting?> getSettings() {
    return (_db.select(
      _db.shopSettings,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
  }

  Future<void> updateSettings({
    String? shopName,
    String? languageCode,
    bool? onboardingDone,
    bool? isAuthenticated,
    String? ownerName,
    String? ownerPhone,
    int? activeStoreId,
    bool? demoMode,
    String? gstOrPhone,
  }) async {
    final existing = await getSettings();
    if (existing == null) {
      await _db
          .into(_db.shopSettings)
          .insert(
            ShopSettingsCompanion.insert(
              id: const Value(1),
              shopName: shopName?.trim().isNotEmpty == true
                  ? shopName!.trim()
                  : SeedData.defaultShopName,
              languageCode: Value(languageCode ?? 'en'),
              onboardingDone: Value(onboardingDone ?? false),
              isAuthenticated: Value(isAuthenticated ?? false),
              ownerName: Value(ownerName),
              ownerPhone: Value(ownerPhone),
              activeStoreId: Value(activeStoreId),
              demoMode: Value(demoMode ?? true),
              gstOrPhone: Value(gstOrPhone),
            ),
          );
      return;
    }
    await (_db.update(_db.shopSettings)..where((t) => t.id.equals(1))).write(
      ShopSettingsCompanion(
        shopName: shopName == null
            ? const Value.absent()
            : Value(shopName.trim()),
        languageCode: languageCode == null
            ? const Value.absent()
            : Value(languageCode),
        onboardingDone: onboardingDone == null
            ? const Value.absent()
            : Value(onboardingDone),
        isAuthenticated: isAuthenticated == null
            ? const Value.absent()
            : Value(isAuthenticated),
        ownerName: ownerName == null
            ? const Value.absent()
            : Value(ownerName.trim()),
        ownerPhone: ownerPhone == null
            ? const Value.absent()
            : Value(ownerPhone.trim()),
        activeStoreId: activeStoreId == null
            ? const Value.absent()
            : Value(activeStoreId),
        demoMode: demoMode == null ? const Value.absent() : Value(demoMode),
        gstOrPhone: gstOrPhone == null
            ? const Value.absent()
            : Value(gstOrPhone.trim().isEmpty ? null : gstOrPhone.trim()),
      ),
    );
  }

  Future<void> signIn({required String phone, String? ownerName}) async {
    await updateSettings(
      isAuthenticated: true,
      ownerPhone: phone.trim(),
      ownerName: ownerName?.trim().isNotEmpty == true
          ? ownerName!.trim()
          : SeedData.defaultOwnerName,
    );
  }

  Future<void> signOut() async {
    await updateSettings(isAuthenticated: false);
  }

  Future<void> resetDemoData({bool markOnboardingDone = true}) {
    return SeedData.resetAndSeed(_db, markOnboardingDone: markOnboardingDone);
  }

  // --- Stores ---

  Stream<List<Store>> watchStores() {
    return (_db.select(
      _db.stores,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();
  }

  Future<List<Store>> getStores() {
    return (_db.select(
      _db.stores,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<Store> createStore({
    required String name,
    required String category,
    String? area,
    bool seedStarterItems = true,
    bool activate = true,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationError('Store name is required', field: 'name');
    }
    final id = await _db
        .into(_db.stores)
        .insert(
          StoresCompanion.insert(
            name: trimmed,
            category: Value(category),
            area: Value(area?.trim().isEmpty == true ? null : area?.trim()),
            isDemo: const Value(false),
            createdAt: DateTime.now(),
          ),
        );
    if (seedStarterItems) {
      await SeedData.seedStarterProductsForStore(
        _db,
        storeId: id,
        category: category,
      );
    }
    if (activate) {
      await updateSettings(
        activeStoreId: id,
        shopName: trimmed,
        onboardingDone: true,
      );
    }
    return (_db.select(_db.stores)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> setActiveStore(Store store) async {
    await updateSettings(
      activeStoreId: store.id,
      shopName: store.name,
      onboardingDone: true,
    );
  }

  // --- Products & Stock ---

  Stream<List<Product>> watchProducts({int? storeId}) {
    final query = _db.select(_db.products)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (storeId != null) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<List<Product>> getProducts({int? storeId}) async {
    final sid = await _resolveStoreId(storeId);
    return (_db.select(_db.products)
          ..where((t) => t.storeId.equals(sid))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<Product> upsertProduct({
    int? id,
    int? storeId,
    required String name,
    required MeasureUnit unit,
    required int sellingPricePaise,
    int? costPricePaise,
    int stockBaseQty = 0,
    int? lowStockThresholdBaseQty,
    String aliases = '',
  }) async {
    if (name.trim().isEmpty) {
      throw const ValidationError('Product name is required', field: 'name');
    }
    if (sellingPricePaise <= 0) {
      throw const ValidationError(
        'Selling price must be greater than zero',
        field: 'price',
      );
    }
    if (id != null) {
      await (_db.update(_db.products)..where((t) => t.id.equals(id))).write(
        ProductsCompanion(
          name: Value(name.trim()),
          unitKey: Value(unit.key),
          sellingPricePaise: Value(sellingPricePaise),
          costPricePaise: Value(costPricePaise),
          stockBaseQty: Value(stockBaseQty),
          lowStockThresholdBaseQty: lowStockThresholdBaseQty == null
              ? const Value.absent()
              : Value(lowStockThresholdBaseQty),
          aliases: Value(aliases.trim().toLowerCase()),
        ),
      );
      return (_db.select(
        _db.products,
      )..where((t) => t.id.equals(id))).getSingle();
    }
    final sid = await _resolveStoreId(storeId);
    final newId = await _db
        .into(_db.products)
        .insert(
          ProductsCompanion.insert(
            storeId: Value(sid),
            name: name.trim(),
            aliases: Value(aliases.trim().toLowerCase()),
            unitKey: unit.key,
            sellingPricePaise: sellingPricePaise,
            costPricePaise: Value(costPricePaise),
            stockBaseQty: Value(stockBaseQty),
            lowStockThresholdBaseQty: Value(
              lowStockThresholdBaseQty ??
                  (unit == MeasureUnit.count ? 10 : 5000),
            ),
            isDemo: const Value(false),
          ),
        );
    return (_db.select(
      _db.products,
    )..where((t) => t.id.equals(newId))).getSingle();
  }

  /// Adds incoming stock items and updates product cost price in one transaction.
  Future<StockEntry> saveStockEntry({
    int? storeId,
    required String idempotencyKey,
    required String supplierName,
    String? billRef,
    required List<StockItemInput> items,
    bool isDemo = false,
  }) async {
    if (items.isEmpty) {
      throw const ValidationError('Add at least one stock item');
    }
    final sid = await _resolveStoreId(storeId);
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.stockEntries)
                ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
              .getSingleOrNull();
      if (existing != null) return existing;

      var totalCost = 0;
      for (final item in items) {
        if (item.baseQuantity <= 0 || item.unitCostPaise <= 0) {
          throw ValidationError(
            'Invalid quantity or cost for ${item.productName}',
          );
        }
        totalCost += item.lineTotalPaise;
      }

      final entryId = await _db
          .into(_db.stockEntries)
          .insert(
            StockEntriesCompanion.insert(
              storeId: Value(sid),
              idempotencyKey: idempotencyKey,
              supplierName: supplierName.trim().isEmpty
                  ? 'Supplier'
                  : supplierName.trim(),
              billRef: Value(
                billRef?.trim().isEmpty == true ? null : billRef?.trim(),
              ),
              totalCostPaise: totalCost,
              isDemo: Value(isDemo),
              createdAt: DateTime.now(),
            ),
          );

      for (final item in items) {
        await _db
            .into(_db.stockEntryItems)
            .insert(
              StockEntryItemsCompanion.insert(
                stockEntryId: entryId,
                productId: item.productId,
                productNameSnapshot: item.productName,
                unitKey: item.unit.key,
                baseQuantity: item.baseQuantity,
                unitCostPaise: item.unitCostPaise,
                lineTotalPaise: item.lineTotalPaise,
              ),
            );
        final product = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(item.productId))).getSingle();
        await (_db.update(
          _db.products,
        )..where((t) => t.id.equals(item.productId))).write(
          ProductsCompanion(
            stockBaseQty: Value(product.stockBaseQty + item.baseQuantity),
            costPricePaise: Value(item.unitCostPaise),
          ),
        );
      }

      return (_db.select(
        _db.stockEntries,
      )..where((t) => t.id.equals(entryId))).getSingle();
    });
  }

  // --- Billing (Single Atomic Transaction + Idempotency + Reversals) ---

  Future<SavedBillResult> saveBill({
    int? storeId,
    required String idempotencyKey,
    required List<BillItemInput> items,
    required String paymentMode,
    int cashReceivedPaise = 0,
    int? customerId,
    String? notes,
    bool isDemo = false,
  }) async {
    if (items.isEmpty) {
      throw const ValidationError('Bill must contain at least one item');
    }
    if (!const {'cash', 'upi', 'udhaar'}.contains(paymentMode)) {
      throw ValidationError('Unsupported payment mode: $paymentMode');
    }
    if (paymentMode == 'udhaar' && customerId == null) {
      throw const ValidationError('Select a customer for Udhaar');
    }
    final sid = await _resolveStoreId(storeId);

    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.bills)
                ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
              .getSingleOrNull();
      if (existing != null) {
        final existingItems = await (_db.select(
          _db.billItems,
        )..where((t) => t.billId.equals(existing.id))).get();
        return SavedBillResult(
          bill: existing,
          items: existingItems,
          wasDuplicate: true,
        );
      }

      var totalPaise = 0;
      for (final item in items) {
        if (item.baseQuantity <= 0) {
          throw ValidationError('Quantity must be > 0 for ${item.productName}');
        }
        if (item.unitPricePaise <= 0) {
          throw ValidationError('Price missing for ${item.productName}');
        }
        totalPaise += item.lineTotalPaise;
      }

      final received = paymentMode == 'cash' ? cashReceivedPaise : 0;
      if (paymentMode == 'cash' && received > 0 && received < totalPaise) {
        throw const ValidationError('Cash received is less than bill total');
      }
      final change = paymentMode == 'cash' && received > 0
          ? computeChangePaise(totalPaise: totalPaise, receivedPaise: received)
          : 0;

      final billCount = await _db
          .customSelect(
            'SELECT COUNT(*) AS cnt FROM bills WHERE store_id = ?',
            variables: [Variable.withInt(sid)],
          )
          .getSingle();
      final nextNumber = (billCount.read<int>('cnt')) + 1;
      final billNumber = 'T-${nextNumber.toString().padLeft(3, '0')}';

      final billId = await _db
          .into(_db.bills)
          .insert(
            BillsCompanion.insert(
              storeId: Value(sid),
              idempotencyKey: idempotencyKey,
              billNumber: billNumber,
              status: const Value('completed'),
              paymentMode: paymentMode,
              customerId: Value(customerId),
              totalPaise: totalPaise,
              cashReceivedPaise: Value(received),
              changePaise: Value(change),
              notes: Value(notes),
              isDemo: Value(isDemo),
              createdAt: DateTime.now(),
            ),
          );

      for (final item in items) {
        int? costSnapshot = item.costPricePaise;
        if (item.productId != null) {
          final product = await (_db.select(
            _db.products,
          )..where((t) => t.id.equals(item.productId!))).getSingleOrNull();
          if (product != null) {
            costSnapshot ??= product.costPricePaise;
            await (_db.update(
              _db.products,
            )..where((t) => t.id.equals(product.id))).write(
              ProductsCompanion(
                stockBaseQty: Value(product.stockBaseQty - item.baseQuantity),
              ),
            );
          }
        }
        await _db
            .into(_db.billItems)
            .insert(
              BillItemsCompanion.insert(
                billId: billId,
                productId: Value(item.productId),
                productNameSnapshot: item.productName,
                unitKey: item.unit.key,
                baseQuantity: item.baseQuantity,
                unitPricePaiseSnapshot: item.unitPricePaise,
                costPricePaiseSnapshot: Value(costSnapshot),
                lineTotalPaise: item.lineTotalPaise,
              ),
            );
      }

      if (paymentMode == 'udhaar' && customerId != null) {
        final customer = await (_db.select(
          _db.customers,
        )..where((t) => t.id.equals(customerId))).getSingle();
        await (_db.update(
          _db.customers,
        )..where((t) => t.id.equals(customerId))).write(
          CustomersCompanion(
            balanceDuePaise: Value(customer.balanceDuePaise + totalPaise),
          ),
        );
        await _db
            .into(_db.khataEntries)
            .insert(
              KhataEntriesCompanion.insert(
                storeId: Value(sid),
                idempotencyKey: 'bill-udhaar-$idempotencyKey',
                customerId: customerId,
                billId: Value(billId),
                entryType: 'udhaar',
                amountDeltaPaise: totalPaise,
                note: Value('Bill $billNumber'),
                isDemo: Value(isDemo),
                createdAt: DateTime.now(),
              ),
            );
      }

      final bill = await (_db.select(
        _db.bills,
      )..where((t) => t.id.equals(billId))).getSingle();
      final savedItems = await (_db.select(
        _db.billItems,
      )..where((t) => t.billId.equals(billId))).get();
      return SavedBillResult(
        bill: bill,
        items: savedItems,
        wasDuplicate: false,
      );
    });
  }

  /// Creates a reversal bill instead of silently deleting the original.
  Future<SavedBillResult> reverseBill(int originalBillId, {String? reason}) {
    return _db.transaction(() async {
      final original = await (_db.select(
        _db.bills,
      )..where((t) => t.id.equals(originalBillId))).getSingleOrNull();
      if (original == null) {
        throw const StorageError('Original bill not found');
      }
      if (original.status == 'reversal') {
        throw const ValidationError('Cannot reverse a reversal bill');
      }
      final existingReversal =
          await (_db.select(_db.bills)
                ..where((t) => t.reversesBillId.equals(originalBillId)))
              .getSingleOrNull();
      if (existingReversal != null) {
        final revItems = await (_db.select(
          _db.billItems,
        )..where((t) => t.billId.equals(existingReversal.id))).get();
        return SavedBillResult(
          bill: existingReversal,
          items: revItems,
          wasDuplicate: true,
        );
      }

      final originalItems = await (_db.select(
        _db.billItems,
      )..where((t) => t.billId.equals(originalBillId))).get();

      final revKey = 'reversal-${original.idempotencyKey}';
      final revId = await _db
          .into(_db.bills)
          .insert(
            BillsCompanion.insert(
              storeId: Value(original.storeId),
              idempotencyKey: revKey,
              billNumber: 'R-${original.billNumber}',
              status: const Value('reversal'),
              reversesBillId: Value(original.id),
              paymentMode: original.paymentMode,
              customerId: Value(original.customerId),
              totalPaise: -original.totalPaise,
              cashReceivedPaise: Value(-original.cashReceivedPaise),
              changePaise: Value(-original.changePaise),
              notes: Value(reason ?? 'Reversal of ${original.billNumber}'),
              isDemo: Value(original.isDemo),
              createdAt: DateTime.now(),
            ),
          );

      for (final item in originalItems) {
        await _db
            .into(_db.billItems)
            .insert(
              BillItemsCompanion.insert(
                billId: revId,
                productId: Value(item.productId),
                productNameSnapshot: item.productNameSnapshot,
                unitKey: item.unitKey,
                baseQuantity: -item.baseQuantity,
                unitPricePaiseSnapshot: item.unitPricePaiseSnapshot,
                costPricePaiseSnapshot: Value(item.costPricePaiseSnapshot),
                lineTotalPaise: -item.lineTotalPaise,
              ),
            );
        if (item.productId != null) {
          final product = await (_db.select(
            _db.products,
          )..where((t) => t.id.equals(item.productId!))).getSingleOrNull();
          if (product != null) {
            await (_db.update(
              _db.products,
            )..where((t) => t.id.equals(product.id))).write(
              ProductsCompanion(
                stockBaseQty: Value(product.stockBaseQty + item.baseQuantity),
              ),
            );
          }
        }
      }

      if (original.paymentMode == 'udhaar' && original.customerId != null) {
        final customer = await (_db.select(
          _db.customers,
        )..where((t) => t.id.equals(original.customerId!))).getSingle();
        await (_db.update(
          _db.customers,
        )..where((t) => t.id.equals(customer.id))).write(
          CustomersCompanion(
            balanceDuePaise: Value(
              customer.balanceDuePaise - original.totalPaise,
            ),
          ),
        );
        await _db
            .into(_db.khataEntries)
            .insert(
              KhataEntriesCompanion.insert(
                storeId: Value(original.storeId),
                idempotencyKey: 'khata-$revKey',
                customerId: customer.id,
                billId: Value(revId),
                entryType: 'reversal',
                amountDeltaPaise: -original.totalPaise,
                note: Value('Reversal of ${original.billNumber}'),
                isDemo: Value(original.isDemo),
                createdAt: DateTime.now(),
              ),
            );
      }

      final revBill = await (_db.select(
        _db.bills,
      )..where((t) => t.id.equals(revId))).getSingle();
      final revItems = await (_db.select(
        _db.billItems,
      )..where((t) => t.billId.equals(revId))).get();
      return SavedBillResult(
        bill: revBill,
        items: revItems,
        wasDuplicate: false,
      );
    });
  }

  Stream<List<Bill>> watchRecentBills({int? storeId, int limit = 30}) {
    final query = _db.select(_db.bills)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);
    if (storeId != null) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<SavedBillResult?> getBillWithItems(int billId) async {
    final bill = await (_db.select(
      _db.bills,
    )..where((t) => t.id.equals(billId))).getSingleOrNull();
    if (bill == null) return null;
    final items = await (_db.select(
      _db.billItems,
    )..where((t) => t.billId.equals(billId))).get();
    return SavedBillResult(bill: bill, items: items, wasDuplicate: false);
  }

  Stream<List<BillWithItems>> watchBillsWithItems({
    int? storeId,
    int limit = 50,
  }) {
    final query = _db.select(_db.bills)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);
    if (storeId != null) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch().asyncMap((bills) async {
      final results = <BillWithItems>[];
      for (final b in bills) {
        final items = await (_db.select(
          _db.billItems,
        )..where((t) => t.billId.equals(b.id))).get();
        results.add(BillWithItems(bill: b, items: items));
      }
      return results;
    });
  }

  Stream<Set<int>> watchReversedBillIds({int? storeId}) {
    final query = _db.select(_db.bills)
      ..where((t) => t.reversesBillId.isNotNull());
    if (storeId != null) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch().map(
      (rows) => rows.map((r) => r.reversesBillId!).toSet(),
    );
  }

  Future<SavedBillResult> replaceBill({
    required int originalBillId,
    required List<BillItemInput> items,
    required String paymentMode,
    int? customerId,
    int cashReceivedPaise = 0,
    String? notes,
  }) async {
    if (items.isEmpty) {
      throw const ValidationError('Bill must contain at least one item');
    }
    if (paymentMode == 'udhaar' && customerId == null) {
      throw const ValidationError('Select a customer for Udhaar');
    }

    return _db.transaction(() async {
      final original = await (_db.select(
        _db.bills,
      )..where((t) => t.id.equals(originalBillId))).getSingleOrNull();
      if (original == null) {
        throw const StorageError('Original bill not found');
      }
      if (original.status == 'reversal') {
        throw const ValidationError('Cannot edit a reversal entry');
      }

      final existingRev =
          await (_db.select(_db.bills)
                ..where((t) => t.reversesBillId.equals(originalBillId)))
              .getSingleOrNull();
      if (existingRev == null) {
        final originalItems = await (_db.select(
          _db.billItems,
        )..where((t) => t.billId.equals(originalBillId))).get();
        final revKey = 'reversal-${original.idempotencyKey}';
        final revId = await _db
            .into(_db.bills)
            .insert(
              BillsCompanion.insert(
                storeId: Value(original.storeId),
                idempotencyKey: revKey,
                billNumber: 'R-${original.billNumber}',
                status: const Value('reversal'),
                reversesBillId: Value(original.id),
                paymentMode: original.paymentMode,
                customerId: Value(original.customerId),
                totalPaise: -original.totalPaise,
                cashReceivedPaise: Value(-original.cashReceivedPaise),
                changePaise: Value(-original.changePaise),
                notes: Value('Edited ${original.billNumber}'),
                isDemo: Value(original.isDemo),
                createdAt: DateTime.now(),
              ),
            );
        for (final item in originalItems) {
          await _db
              .into(_db.billItems)
              .insert(
                BillItemsCompanion.insert(
                  billId: revId,
                  productId: Value(item.productId),
                  productNameSnapshot: item.productNameSnapshot,
                  unitKey: item.unitKey,
                  baseQuantity: -item.baseQuantity,
                  unitPricePaiseSnapshot: item.unitPricePaiseSnapshot,
                  costPricePaiseSnapshot: Value(item.costPricePaiseSnapshot),
                  lineTotalPaise: -item.lineTotalPaise,
                ),
              );
          if (item.productId != null) {
            final prod = await (_db.select(
              _db.products,
            )..where((t) => t.id.equals(item.productId!))).getSingleOrNull();
            if (prod != null) {
              await (_db.update(
                _db.products,
              )..where((t) => t.id.equals(prod.id))).write(
                ProductsCompanion(
                  stockBaseQty: Value(prod.stockBaseQty + item.baseQuantity),
                ),
              );
            }
          }
        }
        if (original.paymentMode == 'udhaar' && original.customerId != null) {
          final cust = await (_db.select(
            _db.customers,
          )..where((t) => t.id.equals(original.customerId!))).getSingle();
          await (_db.update(
            _db.customers,
          )..where((t) => t.id.equals(cust.id))).write(
            CustomersCompanion(
              balanceDuePaise: Value(
                cust.balanceDuePaise - original.totalPaise,
              ),
            ),
          );
          await _db
              .into(_db.khataEntries)
              .insert(
                KhataEntriesCompanion.insert(
                  storeId: Value(original.storeId),
                  idempotencyKey: 'khata-$revKey',
                  customerId: cust.id,
                  billId: Value(revId),
                  entryType: 'reversal',
                  amountDeltaPaise: -original.totalPaise,
                  note: Value('Edited ${original.billNumber}'),
                  isDemo: Value(original.isDemo),
                  createdAt: DateTime.now(),
                ),
              );
        }
      }

      final newKey = _uuid.v4();
      var totalPaise = 0;
      for (final item in items) {
        totalPaise += item.lineTotalPaise;
      }
      final received = paymentMode == 'cash' && cashReceivedPaise >= totalPaise
          ? cashReceivedPaise
          : 0;
      final change = received > 0
          ? computeChangePaise(totalPaise: totalPaise, receivedPaise: received)
          : 0;
      final newBillId = await _db
          .into(_db.bills)
          .insert(
            BillsCompanion.insert(
              storeId: Value(original.storeId),
              idempotencyKey: newKey,
              billNumber: '${original.billNumber}-E',
              status: const Value('completed'),
              paymentMode: paymentMode,
              customerId: Value(customerId),
              totalPaise: totalPaise,
              cashReceivedPaise: Value(received),
              changePaise: Value(change),
              notes: Value(notes ?? 'Updated from ${original.billNumber}'),
              isDemo: Value(original.isDemo),
              createdAt: DateTime.now(),
            ),
          );
      for (final item in items) {
        int? costSnapshot = item.costPricePaise;
        if (item.productId != null) {
          final prod = await (_db.select(
            _db.products,
          )..where((t) => t.id.equals(item.productId!))).getSingleOrNull();
          if (prod != null) {
            costSnapshot ??= prod.costPricePaise;
            await (_db.update(
              _db.products,
            )..where((t) => t.id.equals(prod.id))).write(
              ProductsCompanion(
                stockBaseQty: Value(prod.stockBaseQty - item.baseQuantity),
              ),
            );
          }
        }
        await _db
            .into(_db.billItems)
            .insert(
              BillItemsCompanion.insert(
                billId: newBillId,
                productId: Value(item.productId),
                productNameSnapshot: item.productName,
                unitKey: item.unit.key,
                baseQuantity: item.baseQuantity,
                unitPricePaiseSnapshot: item.unitPricePaise,
                costPricePaiseSnapshot: Value(costSnapshot),
                lineTotalPaise: item.lineTotalPaise,
              ),
            );
      }
      if (paymentMode == 'udhaar' && customerId != null) {
        final cust = await (_db.select(
          _db.customers,
        )..where((t) => t.id.equals(customerId))).getSingle();
        await (_db.update(
          _db.customers,
        )..where((t) => t.id.equals(cust.id))).write(
          CustomersCompanion(
            balanceDuePaise: Value(cust.balanceDuePaise + totalPaise),
          ),
        );
        await _db
            .into(_db.khataEntries)
            .insert(
              KhataEntriesCompanion.insert(
                storeId: Value(original.storeId),
                idempotencyKey: 'bill-udhaar-$newKey',
                customerId: customerId,
                billId: Value(newBillId),
                entryType: 'udhaar',
                amountDeltaPaise: totalPaise,
                note: Value('Bill ${original.billNumber}-E'),
                isDemo: Value(original.isDemo),
                createdAt: DateTime.now(),
              ),
            );
      }

      final updated = await (_db.select(
        _db.bills,
      )..where((t) => t.id.equals(newBillId))).getSingle();
      final updatedItems = await (_db.select(
        _db.billItems,
      )..where((t) => t.billId.equals(newBillId))).get();
      return SavedBillResult(
        bill: updated,
        items: updatedItems,
        wasDuplicate: false,
      );
    });
  }

  // --- Khata / Customers ---

  Stream<List<Customer>> watchCustomers({int? storeId}) {
    final query = _db.select(_db.customers)
      ..orderBy([
        (t) => OrderingTerm.desc(t.balanceDuePaise),
        (t) => OrderingTerm.asc(t.name),
      ]);
    if (storeId != null) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<List<Customer>> getCustomers({int? storeId}) async {
    final sid = await _resolveStoreId(storeId);
    return (_db.select(_db.customers)
          ..where((t) => t.storeId.equals(sid))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Stream<Customer?> watchCustomer(int customerId) {
    return (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(customerId))).watchSingleOrNull();
  }

  /// Fuzzy-matches existing customers in the active store before creating one,
  /// preventing duplicates like "Ramesh" alongside "Ramesh Patel".
  Future<Customer> findOrCreateCustomer({
    int? storeId,
    required String name,
    String? phone,
  }) async {
    final sid = await _resolveStoreId(storeId);
    final existingList = await getCustomers(storeId: sid);
    final matches = matchByName<Customer>(
      query: name,
      items: existingList,
      termsOf: (c) => [c.name],
    );
    if (matches.isNotEmpty) return matches.first;
    return createCustomer(storeId: sid, name: name, phone: phone);
  }

  Future<Customer> createCustomer({
    int? storeId,
    required String name,
    String? phone,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationError('Customer name is required', field: 'name');
    }
    final sid = await _resolveStoreId(storeId);
    final existing =
        await (_db.select(_db.customers)
              ..where((t) => t.storeId.equals(sid))
              ..where((t) => t.name.equals(trimmed)))
            .getSingleOrNull();
    if (existing != null) return existing;
    final id = await _db
        .into(_db.customers)
        .insert(
          CustomersCompanion.insert(
            storeId: Value(sid),
            name: trimmed,
            phone: Value(phone?.trim().isEmpty == true ? null : phone?.trim()),
            isDemo: const Value(false),
          ),
        );
    return (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> recordKhataEntry({
    required int customerId,
    required String entryType,
    required int amountPaise,
    String? note,
    String? idempotencyKey,
  }) async {
    if (amountPaise <= 0) {
      throw const ValidationError('Amount must be greater than zero');
    }
    final delta = entryType == 'payment' ? -amountPaise : amountPaise;
    final key = idempotencyKey ?? _uuid.v4();
    await _db.transaction(() async {
      final exists = await (_db.select(
        _db.khataEntries,
      )..where((t) => t.idempotencyKey.equals(key))).getSingleOrNull();
      if (exists != null) return;

      final customer = await (_db.select(
        _db.customers,
      )..where((t) => t.id.equals(customerId))).getSingle();
      await (_db.update(
        _db.customers,
      )..where((t) => t.id.equals(customerId))).write(
        CustomersCompanion(
          balanceDuePaise: Value(customer.balanceDuePaise + delta),
        ),
      );
      await _db
          .into(_db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              storeId: Value(customer.storeId),
              idempotencyKey: key,
              customerId: customerId,
              entryType: entryType,
              amountDeltaPaise: delta,
              note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
              isDemo: const Value(false),
              createdAt: DateTime.now(),
            ),
          );
    });
  }

  Stream<List<KhataEntry>> watchKhataEntriesForCustomer(int customerId) {
    return (_db.select(_db.khataEntries)
          ..where((t) => t.customerId.equals(customerId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  // --- Expenses ---

  Stream<List<Expense>> watchExpenses({int? storeId}) {
    final query = _db.select(_db.expenses)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (storeId != null) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<Expense> addExpense({
    int? storeId,
    required String title,
    required int amountPaise,
    String category = 'Shop',
  }) async {
    if (title.trim().isEmpty) {
      throw const ValidationError('Expense title is required', field: 'title');
    }
    if (amountPaise <= 0) {
      throw const ValidationError(
        'Amount must be greater than zero',
        field: 'amount',
      );
    }
    final sid = await _resolveStoreId(storeId);
    final id = await _db
        .into(_db.expenses)
        .insert(
          ExpensesCompanion.insert(
            storeId: Value(sid),
            title: title.trim(),
            category: Value(category),
            amountPaise: amountPaise,
            isDemo: const Value(false),
            createdAt: DateTime.now(),
          ),
        );
    return (_db.select(
      _db.expenses,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  // --- Hisaab ---

  Future<DailyHisaab> getDailyHisaab({int? storeId, DateTime? day}) async {
    final sid = await _resolveStoreId(storeId);
    final target = day ?? DateTime.now();
    final start = DateTime(target.year, target.month, target.day);
    final end = start.add(const Duration(days: 1));

    final bills =
        await (_db.select(_db.bills)
              ..where((t) => t.storeId.equals(sid))
              ..where((t) => t.createdAt.isBiggerOrEqualValue(start))
              ..where((t) => t.createdAt.isSmallerThanValue(end)))
            .get();
    final expenses =
        await (_db.select(_db.expenses)
              ..where((t) => t.storeId.equals(sid))
              ..where((t) => t.createdAt.isBiggerOrEqualValue(start))
              ..where((t) => t.createdAt.isSmallerThanValue(end)))
            .get();
    final products = await getProducts(storeId: sid);

    var totalSales = 0;
    var cash = 0;
    var upi = 0;
    var udhaar = 0;
    var grossMargin = 0;
    var missingCost = false;
    var billCount = 0;

    for (final bill in bills) {
      if (bill.status == 'completed') billCount += 1;
      totalSales += bill.totalPaise;
      switch (bill.paymentMode) {
        case 'cash':
          cash += bill.totalPaise;
        case 'upi':
          upi += bill.totalPaise;
        case 'udhaar':
          udhaar += bill.totalPaise;
      }
      final items = await (_db.select(
        _db.billItems,
      )..where((t) => t.billId.equals(bill.id))).get();
      for (final item in items) {
        final cost = item.costPricePaiseSnapshot;
        if (cost == null) {
          missingCost = true;
          continue;
        }
        final unit = MeasureUnit.fromKey(item.unitKey);
        final costTotal = calculateLinePaise(
          baseQuantity: item.baseQuantity,
          ratePaise: cost,
          unit: unit,
        );
        grossMargin += (item.lineTotalPaise - costTotal);
      }
    }

    var totalExpenses = 0;
    for (final e in expenses) {
      totalExpenses += e.amountPaise;
    }

    final lowStock = products
        .where((p) => p.stockBaseQty <= p.lowStockThresholdBaseQty)
        .toList();

    return DailyHisaab(
      totalSalesPaise: totalSales,
      cashPaise: cash,
      upiPaise: upi,
      udhaarPaise: udhaar,
      expensesPaise: totalExpenses,
      estimatedProfitPaise: grossMargin - totalExpenses,
      isProfitEstimate: missingCost || grossMargin == 0,
      billCount: billCount,
      lowStockProducts: lowStock,
    );
  }
}
