import 'dart:convert';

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

  final String? productId;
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

  final String productId;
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

/// Incoming stock whose purchase price is not known yet.
class UnpricedStockInput {
  const UnpricedStockInput({
    required this.productId,
    required this.baseQuantity,
  });

  final String productId;
  final int baseQuantity;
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
///
/// Every non-demo mutation writes its [Outbox] row in the same SQLite
/// transaction so offline edits can never be lost before syncing.
class ShopRepository {
  ShopRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  DateTime _nowUtc() => DateTime.now().toUtc();

  Future<String> _resolveStoreId(String? storeId) async {
    if (storeId != null && storeId.isNotEmpty) return storeId;
    final settings = await getSettings();
    if (settings?.activeStoreId != null &&
        settings!.activeStoreId!.isNotEmpty) {
      return settings.activeStoreId!;
    }
    final stores = await getStores();
    if (stores.isNotEmpty) return stores.first.id;
    throw const StorageError('No store configured yet');
  }

  Future<void> _enqueueOutbox({
    required String entityType,
    required String entityId,
    required String storeId,
    required String operation,
    required Map<String, Object?> payload,
    required String idempotencyKey,
    required DateTime now,
  }) async {
    await _db
        .into(_db.outbox)
        .insert(
          OutboxCompanion.insert(
            id: _uuid.v4(),
            entityType: entityType,
            entityId: entityId,
            storeId: storeId,
            operation: operation,
            payloadJson: jsonEncode(payload),
            idempotencyKey: idempotencyKey,
            createdAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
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
    String? ownerUserId,
    bool clearOwnerUserId = false,
    String? ownerName,
    String? ownerEmail,
    bool clearOwnerEmail = false,
    String? ownerPhone,
    String? activeStoreId,
    bool clearActiveStoreId = false,
    bool? demoMode,
    String? gstOrPhone,
    DateTime? lastSyncAt,
    bool clearLastSyncAt = false,
    String? lastSyncError,
    bool clearLastSyncError = false,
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
              ownerUserId: Value(ownerUserId),
              ownerName: Value(ownerName),
              ownerEmail: Value(ownerEmail),
              ownerPhone: Value(ownerPhone),
              activeStoreId: Value(activeStoreId),
              demoMode: Value(demoMode ?? true),
              gstOrPhone: Value(gstOrPhone),
              lastSyncAt: Value(lastSyncAt),
              lastSyncError: Value(lastSyncError),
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
        ownerUserId: clearOwnerUserId
            ? const Value(null)
            : (ownerUserId == null ? const Value.absent() : Value(ownerUserId)),
        ownerName: ownerName == null
            ? const Value.absent()
            : Value(ownerName.trim()),
        ownerEmail: clearOwnerEmail
            ? const Value(null)
            : (ownerEmail == null
                  ? const Value.absent()
                  : Value(ownerEmail.trim())),
        ownerPhone: ownerPhone == null
            ? const Value.absent()
            : Value(ownerPhone.trim()),
        activeStoreId: clearActiveStoreId
            ? const Value(null)
            : (activeStoreId == null
                  ? const Value.absent()
                  : Value(activeStoreId)),
        demoMode: demoMode == null ? const Value.absent() : Value(demoMode),
        gstOrPhone: gstOrPhone == null
            ? const Value.absent()
            : Value(gstOrPhone.trim().isEmpty ? null : gstOrPhone.trim()),
        lastSyncAt: clearLastSyncAt
            ? const Value(null)
            : (lastSyncAt == null
                  ? const Value.absent()
                  : Value(lastSyncAt.toUtc())),
        lastSyncError: clearLastSyncError
            ? const Value(null)
            : (lastSyncError == null
                  ? const Value.absent()
                  : Value(lastSyncError)),
      ),
    );
  }

  Future<void> signIn({
    String? userId,
    String? email,
    String? phone,
    String? ownerName,
    bool wipeIfDifferentUser = true,
  }) async {
    final existing = await getSettings();
    final isDemoToReal =
        userId != null &&
        existing?.ownerUserId == null &&
        (existing?.demoMode ?? false);
    final isDifferentAccount =
        wipeIfDifferentUser &&
        userId != null &&
        existing?.ownerUserId != null &&
        existing!.ownerUserId != userId;
    final shouldClear = isDemoToReal || isDifferentAccount;
    if (shouldClear) {
      await SeedData.clearAllData(_db);
    }
    await updateSettings(
      isAuthenticated: true,
      ownerUserId: userId,
      ownerEmail: email,
      ownerPhone: phone,
      ownerName: ownerName?.trim().isNotEmpty == true
          ? ownerName!.trim()
          : (email?.split('@').first ?? SeedData.defaultOwnerName),
      clearActiveStoreId: shouldClear,
      demoMode: userId == null,
      clearLastSyncAt: shouldClear,
      clearLastSyncError: true,
    );
  }

  /// Signs out locally. Wipes user-scoped tables so two accounts never mix
  /// on the same device while preserving language & onboarding state.
  Future<void> signOut({bool clearLocalData = true}) async {
    if (clearLocalData) {
      await SeedData.clearAllData(_db);
    }
    await updateSettings(
      isAuthenticated: false,
      clearOwnerUserId: true,
      clearOwnerEmail: true,
      clearActiveStoreId: clearLocalData,
      clearLastSyncAt: clearLocalData,
      clearLastSyncError: true,
    );
  }

  Future<void> resetDemoData({bool markOnboardingDone = true}) {
    return SeedData.resetAndSeed(_db, markOnboardingDone: markOnboardingDone);
  }

  /// Recomputes cached `products.stockBaseQty` and `customers.balanceDuePaise`
  /// directly from the append-only `stock_movements` and `khata_entries` ledgers.
  Future<void> recomputeBalancesFromLedgers({String? storeId}) async {
    await _db.transaction(() async {
      final prodQuery = _db.select(_db.products);
      if (storeId != null) prodQuery.where((t) => t.storeId.equals(storeId));
      final products = await prodQuery.get();
      for (final p in products) {
        final row = await _db
            .customSelect(
              'SELECT COALESCE(SUM(delta_base_qty), 0) AS qty '
              'FROM stock_movements WHERE store_id = ? AND product_id = ? AND deleted_at IS NULL',
              variables: [
                Variable.withString(p.storeId),
                Variable.withString(p.id),
              ],
            )
            .getSingle();
        final qty = row.read<int>('qty');
        if (qty != p.stockBaseQty) {
          await (_db.update(_db.products)..where((t) => t.id.equals(p.id)))
              .write(ProductsCompanion(stockBaseQty: Value(qty)));
        }
      }

      final custQuery = _db.select(_db.customers);
      if (storeId != null) custQuery.where((t) => t.storeId.equals(storeId));
      final customers = await custQuery.get();
      for (final c in customers) {
        final row = await _db
            .customSelect(
              'SELECT COALESCE(SUM(amount_delta_paise), 0) AS bal '
              'FROM khata_entries WHERE store_id = ? AND customer_id = ? AND deleted_at IS NULL',
              variables: [
                Variable.withString(c.storeId),
                Variable.withString(c.id),
              ],
            )
            .getSingle();
        final bal = row.read<int>('bal');
        if (bal != c.balanceDuePaise) {
          await (_db.update(_db.customers)..where((t) => t.id.equals(c.id)))
              .write(CustomersCompanion(balanceDuePaise: Value(bal)));
        }
      }
    });
  }

  // --- Stores ---

  Stream<List<Store>> watchStores() {
    return (_db.select(_db.stores)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<List<Store>> getStores() {
    return (_db.select(_db.stores)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<Store> createStore({
    required String name,
    required String category,
    String? area,
    bool seedStarterItems = true,
    bool activate = true,
    bool isDemo = false,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationError('Store name is required', field: 'name');
    }
    final cleanArea = area?.trim().isEmpty == true ? null : area?.trim();
    final now = _nowUtc();
    final id = _uuid.v4();
    final idemKey = _uuid.v4();

    final store = await _db.transaction(() async {
      await _db
          .into(_db.stores)
          .insert(
            StoresCompanion.insert(
              id: id,
              idempotencyKey: idemKey,
              name: trimmed,
              category: Value(category),
              area: Value(cleanArea),
              isDemo: Value(isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (!isDemo) {
        await _enqueueOutbox(
          entityType: 'store',
          entityId: id,
          storeId: id,
          operation: 'upsert',
          idempotencyKey: 'store-$idemKey',
          now: now,
          payload: {
            'id': id,
            'idempotency_key': idemKey,
            'name': trimmed,
            'category': category,
            'area': cleanArea,
            'is_demo': isDemo,
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
      if (seedStarterItems) {
        final starters = await SeedData.seedStarterProductsForStore(
          _db,
          storeId: id,
          category: category,
          isDemo: isDemo,
        );
        if (!isDemo) {
          for (final item in starters) {
            final p = item.product;
            await _enqueueOutbox(
              entityType: 'product',
              entityId: p.id,
              storeId: id,
              operation: 'upsert',
              idempotencyKey: 'prod-${p.idempotencyKey}',
              now: p.createdAt,
              payload: {
                'id': p.id,
                'store_id': p.storeId,
                'idempotency_key': p.idempotencyKey,
                'name': p.name,
                'aliases': p.aliases,
                'unit_key': p.unitKey,
                'selling_price_paise': p.sellingPricePaise,
                'cost_price_paise': p.costPricePaise,
                'low_stock_threshold_base_qty': p.lowStockThresholdBaseQty,
                'is_demo': false,
                'created_at': p.createdAt.toIso8601String(),
                'updated_at': p.updatedAt.toIso8601String(),
              },
            );
            final mov = item.openingMovement;
            if (mov != null) {
              await _enqueueOutbox(
                entityType: 'stock_movement',
                entityId: mov.id,
                storeId: id,
                operation: 'rpc',
                idempotencyKey: 'sm-${mov.idempotencyKey}',
                now: mov.createdAt,
                payload: {
                  'p_movement_id': mov.id,
                  'p_store_id': mov.storeId,
                  'p_product_id': mov.productId,
                  'p_idempotency_key': mov.idempotencyKey,
                  'p_reason': mov.reason,
                  'p_delta_base_qty': mov.deltaBaseQty,
                  'p_created_at': mov.createdAt.toIso8601String(),
                },
              );
            }
          }
        }
      }
      return (_db.select(
        _db.stores,
      )..where((t) => t.id.equals(id))).getSingle();
    });

    if (activate) {
      await updateSettings(
        activeStoreId: store.id,
        shopName: trimmed,
        onboardingDone: true,
      );
    }
    return store;
  }

  Future<void> setActiveStore(Store store) async {
    await updateSettings(
      activeStoreId: store.id,
      shopName: store.name,
      onboardingDone: true,
    );
  }

  /// Renames/updates a store and queues the upsert in the same transaction.
  Future<Store> updateStore({
    required String storeId,
    required String name,
    String? category,
    String? area,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationError('Store name is required', field: 'name');
    }
    final now = _nowUtc();
    final updated = await _db.transaction(() async {
      final existing = await (_db.select(
        _db.stores,
      )..where((t) => t.id.equals(storeId))).getSingle();
      final nextCat = category ?? existing.category;
      final nextArea = area == null
          ? existing.area
          : (area.trim().isEmpty ? null : area.trim());
      await (_db.update(_db.stores)..where((t) => t.id.equals(storeId))).write(
        StoresCompanion(
          name: Value(trimmed),
          category: Value(nextCat),
          area: Value(nextArea),
          updatedAt: Value(now),
        ),
      );
      if (!existing.isDemo) {
        await _enqueueOutbox(
          entityType: 'store',
          entityId: storeId,
          storeId: storeId,
          operation: 'upsert',
          idempotencyKey: 'store-upd-$storeId-${now.microsecondsSinceEpoch}',
          now: now,
          payload: {
            'id': storeId,
            'idempotency_key': existing.idempotencyKey,
            'name': trimmed,
            'category': nextCat,
            'area': nextArea,
            'is_demo': existing.isDemo,
            'created_at': existing.createdAt.toUtc().toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
      return (_db.select(
        _db.stores,
      )..where((t) => t.id.equals(storeId))).getSingle();
    });
    final settings = await getSettings();
    if (settings?.activeStoreId == storeId) {
      await updateSettings(shopName: trimmed);
    }
    return updated;
  }

  /// Soft-deletes a product locally and queues the tombstone for Supabase.
  Future<void> softDeleteProduct(String productId) async {
    final now = _nowUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(productId))).getSingleOrNull();
      if (existing == null || existing.deletedAt != null) return;
      await (_db.update(
        _db.products,
      )..where((t) => t.id.equals(productId))).write(
        ProductsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      if (!existing.isDemo) {
        await _enqueueOutbox(
          entityType: 'product',
          entityId: productId,
          storeId: existing.storeId,
          operation: 'upsert',
          idempotencyKey: 'prod-del-$productId-${now.microsecondsSinceEpoch}',
          now: now,
          payload: {
            'id': productId,
            'store_id': existing.storeId,
            'idempotency_key': existing.idempotencyKey,
            'name': existing.name,
            'aliases': existing.aliases,
            'unit_key': existing.unitKey,
            'selling_price_paise': existing.sellingPricePaise,
            'cost_price_paise': existing.costPricePaise,
            'low_stock_threshold_base_qty': existing.lowStockThresholdBaseQty,
            'is_demo': existing.isDemo,
            'created_at': existing.createdAt.toUtc().toIso8601String(),
            'updated_at': now.toIso8601String(),
            'deleted_at': now.toIso8601String(),
          },
        );
      }
    });
  }

  // --- Products & Stock ---

  Stream<List<Product>> watchProducts({String? storeId}) {
    final query = _db.select(_db.products)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (storeId != null && storeId.isNotEmpty) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<List<Product>> getProducts({String? storeId}) async {
    final sid = await _resolveStoreId(storeId);
    return (_db.select(_db.products)
          ..where((t) => t.storeId.equals(sid))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<Product> upsertProduct({
    String? id,
    String? storeId,
    required String name,
    required MeasureUnit unit,
    required int sellingPricePaise,
    int? costPricePaise,
    int stockBaseQty = 0,
    int? lowStockThresholdBaseQty,
    String aliases = '',
    bool isDemo = false,
  }) async {
    if (name.trim().isEmpty) {
      throw const ValidationError('Product name is required', field: 'name');
    }
    if (sellingPricePaise < 0) {
      throw const ValidationError(
        'Selling price cannot be negative',
        field: 'price',
      );
    }
    final now = _nowUtc();
    final cleanName = name.trim();
    final cleanAliases = aliases.trim().toLowerCase();

    return _db.transaction(() async {
      if (id != null) {
        final existing = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(id))).getSingle();
        final threshold =
            lowStockThresholdBaseQty ?? existing.lowStockThresholdBaseQty;
        final stockDelta = stockBaseQty - existing.stockBaseQty;

        await (_db.update(_db.products)..where((t) => t.id.equals(id))).write(
          ProductsCompanion(
            name: Value(cleanName),
            unitKey: Value(unit.key),
            sellingPricePaise: Value(sellingPricePaise),
            costPricePaise: Value(costPricePaise),
            stockBaseQty: Value(stockBaseQty),
            lowStockThresholdBaseQty: Value(threshold),
            aliases: Value(cleanAliases),
            updatedAt: Value(now),
          ),
        );

        if (!existing.isDemo) {
          await _enqueueOutbox(
            entityType: 'product',
            entityId: id,
            storeId: existing.storeId,
            operation: 'upsert',
            idempotencyKey: 'prod-upd-$id-${now.microsecondsSinceEpoch}',
            now: now,
            payload: {
              'id': id,
              'store_id': existing.storeId,
              'idempotency_key': existing.idempotencyKey,
              'name': cleanName,
              'aliases': cleanAliases,
              'unit_key': unit.key,
              'selling_price_paise': sellingPricePaise,
              'cost_price_paise': costPricePaise,
              'low_stock_threshold_base_qty': threshold,
              'is_demo': existing.isDemo,
              'updated_at': now.toIso8601String(),
            },
          );
        }

        if (stockDelta != 0) {
          final movId = _uuid.v4();
          final movKey = 'adj-$id-${now.microsecondsSinceEpoch}';
          await _db
              .into(_db.stockMovements)
              .insert(
                StockMovementsCompanion.insert(
                  id: movId,
                  storeId: existing.storeId,
                  productId: id,
                  idempotencyKey: movKey,
                  reason: 'adjustment',
                  deltaBaseQty: stockDelta,
                  createdAt: now,
                  updatedAt: now,
                ),
              );
          if (!existing.isDemo) {
            await _enqueueOutbox(
              entityType: 'stock_movement',
              entityId: movId,
              storeId: existing.storeId,
              operation: 'rpc',
              idempotencyKey: 'sm-$movKey',
              now: now,
              payload: {
                'p_movement_id': movId,
                'p_store_id': existing.storeId,
                'p_product_id': id,
                'p_idempotency_key': movKey,
                'p_reason': 'adjustment',
                'p_delta_base_qty': stockDelta,
                'p_created_at': now.toIso8601String(),
              },
            );
          }
        }
        return (_db.select(
          _db.products,
        )..where((t) => t.id.equals(id))).getSingle();
      }

      final sid = await _resolveStoreId(storeId);
      // Match Postgres case-insensitive active unique index to avoid 23505 sync conflicts.
      final dupeRow = await _db
          .customSelect(
            'SELECT id FROM products WHERE store_id = ? AND LOWER(name) = LOWER(?) AND deleted_at IS NULL LIMIT 1',
            variables: [
              Variable.withString(sid),
              Variable.withString(cleanName),
            ],
          )
          .getSingleOrNull();
      if (dupeRow != null) {
        final dupeId = dupeRow.read<String>('id');
        return upsertProduct(
          id: dupeId,
          storeId: sid,
          name: cleanName,
          unit: unit,
          sellingPricePaise: sellingPricePaise,
          costPricePaise: costPricePaise,
          stockBaseQty: stockBaseQty,
          lowStockThresholdBaseQty: lowStockThresholdBaseQty,
          aliases: aliases,
          isDemo: isDemo,
        );
      }
      final newId = _uuid.v4();
      final idemKey = _uuid.v4();
      final threshold =
          lowStockThresholdBaseQty ?? (unit == MeasureUnit.count ? 10 : 5000);
      await _db
          .into(_db.products)
          .insert(
            ProductsCompanion.insert(
              id: newId,
              storeId: sid,
              idempotencyKey: idemKey,
              name: cleanName,
              aliases: Value(cleanAliases),
              unitKey: unit.key,
              sellingPricePaise: sellingPricePaise,
              costPricePaise: Value(costPricePaise),
              stockBaseQty: Value(stockBaseQty),
              lowStockThresholdBaseQty: Value(threshold),
              isDemo: Value(isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (!isDemo) {
        await _enqueueOutbox(
          entityType: 'product',
          entityId: newId,
          storeId: sid,
          operation: 'upsert',
          idempotencyKey: 'prod-$idemKey',
          now: now,
          payload: {
            'id': newId,
            'store_id': sid,
            'idempotency_key': idemKey,
            'name': cleanName,
            'aliases': cleanAliases,
            'unit_key': unit.key,
            'selling_price_paise': sellingPricePaise,
            'cost_price_paise': costPricePaise,
            'low_stock_threshold_base_qty': threshold,
            'is_demo': isDemo,
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
      if (stockBaseQty != 0) {
        final movId = _uuid.v4();
        final movKey = 'open-$idemKey';
        await _db
            .into(_db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                id: movId,
                storeId: sid,
                productId: newId,
                idempotencyKey: movKey,
                reason: 'opening',
                deltaBaseQty: stockBaseQty,
                createdAt: now,
                updatedAt: now,
              ),
            );
        if (!isDemo) {
          await _enqueueOutbox(
            entityType: 'stock_movement',
            entityId: movId,
            storeId: sid,
            operation: 'rpc',
            idempotencyKey: 'sm-$movKey',
            now: now,
            payload: {
              'p_movement_id': movId,
              'p_store_id': sid,
              'p_product_id': newId,
              'p_idempotency_key': movKey,
              'p_reason': 'opening',
              'p_delta_base_qty': stockBaseQty,
              'p_created_at': now.toIso8601String(),
            },
          );
        }
      }
      return (_db.select(
        _db.products,
      )..where((t) => t.id.equals(newId))).getSingle();
    });
  }

  /// Adds incoming stock items and updates product cost price in one transaction.
  Future<StockEntry> saveStockEntry({
    String? storeId,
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
    final now = _nowUtc();
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.stockEntries)
                ..where((t) => t.storeId.equals(sid))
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

      final cleanSupplier = supplierName.trim().isEmpty
          ? 'Supplier'
          : supplierName.trim();
      final cleanRef = billRef?.trim().isEmpty == true ? null : billRef?.trim();
      final entryId = _uuid.v4();

      await _db
          .into(_db.stockEntries)
          .insert(
            StockEntriesCompanion.insert(
              id: entryId,
              storeId: sid,
              idempotencyKey: idempotencyKey,
              supplierName: cleanSupplier,
              billRef: Value(cleanRef),
              totalCostPaise: totalCost,
              isDemo: Value(isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );

      final rpcItems = <Map<String, Object?>>[];
      var idx = 0;
      for (final item in items) {
        idx += 1;
        final itemId = _uuid.v4();
        final movId = _uuid.v4();
        final lineTotal = item.lineTotalPaise;
        await _db
            .into(_db.stockEntryItems)
            .insert(
              StockEntryItemsCompanion.insert(
                id: itemId,
                storeId: sid,
                stockEntryId: entryId,
                productId: item.productId,
                productNameSnapshot: item.productName,
                unitKey: item.unit.key,
                baseQuantity: item.baseQuantity,
                unitCostPaise: item.unitCostPaise,
                lineTotalPaise: lineTotal,
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _db
            .into(_db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                id: movId,
                storeId: sid,
                productId: item.productId,
                idempotencyKey: '$idempotencyKey-rsm-$idx',
                reason: 'restock',
                deltaBaseQty: item.baseQuantity,
                refStockEntryId: Value(entryId),
                createdAt: now,
                updatedAt: now,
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
            updatedAt: Value(now),
          ),
        );
        rpcItems.add({
          'id': itemId,
          'stock_movement_id': movId,
          'product_id': item.productId,
          'product_name_snapshot': item.productName,
          'unit_key': item.unit.key,
          'base_quantity': item.baseQuantity,
          'unit_cost_paise': item.unitCostPaise,
          'line_total_paise': lineTotal,
        });
      }

      if (!isDemo) {
        await _enqueueOutbox(
          entityType: 'stock_entry',
          entityId: entryId,
          storeId: sid,
          operation: 'rpc',
          idempotencyKey: 'stock-entry-$idempotencyKey',
          now: now,
          payload: {
            'p_entry_id': entryId,
            'p_store_id': sid,
            'p_idempotency_key': idempotencyKey,
            'p_supplier_name': cleanSupplier,
            'p_bill_ref': cleanRef,
            'p_total_cost_paise': totalCost,
            'p_is_demo': isDemo,
            'p_created_at': now.toIso8601String(),
            'p_items': rpcItems,
          },
        );
      }

      return (_db.select(
        _db.stockEntries,
      )..where((t) => t.id.equals(entryId))).getSingle();
    });
  }

  /// Saves one received delivery in a single local transaction. Priced rows
  /// become a stock entry; unpriced rows only add quantity (a stock
  /// adjustment), so an unknown cost is never recorded as zero. Repeating
  /// the same [idempotencyKey] changes nothing.
  Future<void> receiveStock({
    String? storeId,
    required String idempotencyKey,
    required String supplierName,
    String? billRef,
    List<StockItemInput> priced = const [],
    List<UnpricedStockInput> unpriced = const [],
    bool isDemo = false,
  }) async {
    if (priced.isEmpty && unpriced.isEmpty) {
      throw const ValidationError('Add at least one stock item');
    }
    final sid = await _resolveStoreId(storeId);
    await _db.transaction(() async {
      if (priced.isNotEmpty) {
        await saveStockEntry(
          storeId: sid,
          idempotencyKey: idempotencyKey,
          supplierName: supplierName,
          billRef: billRef,
          items: priced,
          isDemo: isDemo,
        );
      }
      for (var i = 0; i < unpriced.length; i++) {
        final item = unpriced[i];
        if (item.baseQuantity <= 0) {
          throw const ValidationError('Quantity must be greater than zero');
        }
        final key = '$idempotencyKey-unp-$i';
        final done =
            await (_db.select(_db.stockMovements)
                  ..where((t) => t.storeId.equals(sid))
                  ..where((t) => t.idempotencyKey.equals(key)))
                .getSingleOrNull();
        if (done != null) continue;
        final product = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(item.productId))).getSingle();
        final now = _nowUtc();
        final movementId = _uuid.v4();
        await _db
            .into(_db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                id: movementId,
                storeId: sid,
                productId: item.productId,
                idempotencyKey: key,
                reason: 'adjustment',
                deltaBaseQty: item.baseQuantity,
                createdAt: now,
                updatedAt: now,
              ),
            );
        await (_db.update(
          _db.products,
        )..where((t) => t.id.equals(item.productId))).write(
          ProductsCompanion(
            stockBaseQty: Value(product.stockBaseQty + item.baseQuantity),
            updatedAt: Value(now),
          ),
        );
        if (!isDemo && !product.isDemo) {
          await _enqueueOutbox(
            entityType: 'stock_movement',
            entityId: movementId,
            storeId: sid,
            operation: 'rpc',
            idempotencyKey: 'sm-$key',
            now: now,
            payload: {
              'p_movement_id': movementId,
              'p_store_id': sid,
              'p_product_id': item.productId,
              'p_idempotency_key': key,
              'p_reason': 'adjustment',
              'p_delta_base_qty': item.baseQuantity,
              'p_created_at': now.toIso8601String(),
            },
          );
        }
      }
    });
  }

  /// Persists a selling price entered during billing so the user is never asked
  /// again on future bills.
  ///
  /// - If [productId] is given and its selling price is still `0` (pending),
  ///   sets it to [sellingPricePaise]. Existing non-zero prices are preserved.
  /// - If [productId] is null (a newly spoken item not yet in stock), creates
  ///   or matches the product by case-insensitive name and saves its price.
  /// Returns the persisted product ID.
  Future<String?> saveBillingSellingPrice({
    String? productId,
    String? storeId,
    required String name,
    required MeasureUnit unit,
    required int sellingPricePaise,
    bool isDemo = false,
  }) async {
    final cleanName = name.trim();
    if (sellingPricePaise <= 0 || cleanName.isEmpty) return productId;
    return _db.transaction(() async {
      if (productId != null) {
        final p = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(productId))).getSingleOrNull();
        if (p == null) return null;
        if (p.sellingPricePaise > 0) return p.id;
        await upsertProduct(
          id: p.id,
          name: p.name,
          unit: MeasureUnit.fromKey(p.unitKey),
          sellingPricePaise: sellingPricePaise,
          costPricePaise: p.costPricePaise,
          stockBaseQty: p.stockBaseQty,
          lowStockThresholdBaseQty: p.lowStockThresholdBaseQty,
          aliases: p.aliases,
          isDemo: p.isDemo,
        );
        return p.id;
      }

      final sid = await _resolveStoreId(storeId);
      final dupeRow = await _db
          .customSelect(
            'SELECT id, selling_price_paise FROM products '
            'WHERE store_id = ? AND LOWER(name) = LOWER(?) AND deleted_at IS NULL LIMIT 1',
            variables: [
              Variable.withString(sid),
              Variable.withString(cleanName),
            ],
          )
          .getSingleOrNull();
      if (dupeRow != null) {
        final dupeId = dupeRow.read<String>('id');
        final existingPrice = dupeRow.read<int>('selling_price_paise');
        if (existingPrice <= 0) {
          await setProductSellingPriceIfUnset(dupeId, sellingPricePaise);
        }
        return dupeId;
      }

      final created = await upsertProduct(
        storeId: sid,
        name: cleanName,
        unit: unit,
        sellingPricePaise: sellingPricePaise,
        stockBaseQty: 0,
        isDemo: isDemo,
      );
      return created.id;
    });
  }

  /// Saves a selling price on a product that was previously left "price pending"
  /// (`sellingPricePaise == 0`), keeping existing non-zero prices untouched.
  Future<void> setProductSellingPriceIfUnset(
    String productId,
    int sellingPricePaise,
  ) async {
    if (sellingPricePaise <= 0) return;
    await _db.transaction(() async {
      final p = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(productId))).getSingleOrNull();
      if (p == null || p.sellingPricePaise > 0) return;
      await upsertProduct(
        id: p.id,
        name: p.name,
        unit: MeasureUnit.fromKey(p.unitKey),
        sellingPricePaise: sellingPricePaise,
        costPricePaise: p.costPricePaise,
        stockBaseQty: p.stockBaseQty,
        lowStockThresholdBaseQty: p.lowStockThresholdBaseQty,
        aliases: p.aliases,
        isDemo: p.isDemo,
      );
    });
  }

  /// Remembers a supplier's wording for a product so it matches next time.
  Future<void> addProductAlias(String productId, String alias) async {
    final clean = alias.replaceAll(',', ' ').trim().toLowerCase();
    if (clean.isEmpty) return;
    await _db.transaction(() async {
      final p = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(productId))).getSingle();
      final aliases = p.aliases
          .split(',')
          .map((a) => a.trim())
          .where((a) => a.isNotEmpty)
          .toList();
      if (p.name.toLowerCase() == clean || aliases.contains(clean)) return;
      // Reuses the product update path so the alias syncs to the cloud.
      await upsertProduct(
        id: p.id,
        name: p.name,
        unit: MeasureUnit.fromKey(p.unitKey),
        sellingPricePaise: p.sellingPricePaise,
        costPricePaise: p.costPricePaise,
        stockBaseQty: p.stockBaseQty,
        aliases: [...aliases, clean].join(','),
      );
    });
  }

  /// Whether this file, or this supplier's bill number, was already saved.
  Future<bool> wasStockImported({
    required String storeId,
    required String keyPrefix,
    String? supplierName,
    String? billRef,
  }) async {
    final entries = await (_db.select(
      _db.stockEntries,
    )..where((t) => t.storeId.equals(storeId))).get();
    final ref = billRef?.trim().toLowerCase() ?? '';
    final supplier = supplierName?.trim().toLowerCase() ?? '';
    if (entries.any(
      (e) =>
          e.idempotencyKey.startsWith(keyPrefix) ||
          (ref.isNotEmpty &&
              e.billRef?.toLowerCase() == ref &&
              e.supplierName.toLowerCase() == supplier),
    )) {
      return true;
    }
    final movements = await (_db.select(
      _db.stockMovements,
    )..where((t) => t.storeId.equals(storeId))).get();
    return movements.any((m) => m.idempotencyKey.startsWith(keyPrefix));
  }

  // --- Billing (Single Atomic Transaction + Idempotency + Reversals) ---

  Future<SavedBillResult> saveBill({
    String? storeId,
    required String idempotencyKey,
    required List<BillItemInput> items,
    required String paymentMode,
    int cashReceivedPaise = 0,
    String? customerId,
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
    final now = _nowUtc();

    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.bills)
                ..where((t) => t.storeId.equals(sid))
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
            variables: [Variable.withString(sid)],
          )
          .getSingle();
      final nextNumber = (billCount.read<int>('cnt')) + 1;
      final billNumber = 'T-${nextNumber.toString().padLeft(3, '0')}';
      final billId = _uuid.v4();

      await _db
          .into(_db.bills)
          .insert(
            BillsCompanion.insert(
              id: billId,
              storeId: sid,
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
              createdAt: now,
              updatedAt: now,
            ),
          );

      final rpcItems = <Map<String, Object?>>[];
      var idx = 0;
      for (final item in items) {
        idx += 1;
        final itemId = _uuid.v4();
        final movId = _uuid.v4();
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
                updatedAt: Value(now),
              ),
            );
            await _db
                .into(_db.stockMovements)
                .insert(
                  StockMovementsCompanion.insert(
                    id: movId,
                    storeId: sid,
                    productId: product.id,
                    idempotencyKey: '$idempotencyKey-sm-$idx',
                    reason: 'sale',
                    deltaBaseQty: -item.baseQuantity,
                    refBillId: Value(billId),
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          }
        }
        final lineTotal = item.lineTotalPaise;
        await _db
            .into(_db.billItems)
            .insert(
              BillItemsCompanion.insert(
                id: itemId,
                storeId: sid,
                billId: billId,
                productId: Value(item.productId),
                productNameSnapshot: item.productName,
                unitKey: item.unit.key,
                baseQuantity: item.baseQuantity,
                unitPricePaiseSnapshot: item.unitPricePaise,
                costPricePaiseSnapshot: Value(costSnapshot),
                lineTotalPaise: lineTotal,
                createdAt: now,
                updatedAt: now,
              ),
            );
        rpcItems.add({
          'id': itemId,
          'stock_movement_id': movId,
          'product_id': item.productId,
          'product_name_snapshot': item.productName,
          'unit_key': item.unit.key,
          'base_quantity': item.baseQuantity,
          'unit_price_paise_snapshot': item.unitPricePaise,
          'cost_price_paise_snapshot': costSnapshot,
          'line_total_paise': lineTotal,
        });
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
            updatedAt: Value(now),
          ),
        );
        await _db
            .into(_db.khataEntries)
            .insert(
              KhataEntriesCompanion.insert(
                id: _uuid.v4(),
                storeId: sid,
                idempotencyKey: 'bill-udhaar-$idempotencyKey',
                customerId: customerId,
                billId: Value(billId),
                entryType: 'udhaar',
                amountDeltaPaise: totalPaise,
                note: Value('Bill $billNumber'),
                isDemo: Value(isDemo),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      if (!isDemo) {
        await _enqueueOutbox(
          entityType: 'bill',
          entityId: billId,
          storeId: sid,
          operation: 'rpc',
          idempotencyKey: 'bill-$idempotencyKey',
          now: now,
          payload: {
            'p_bill_id': billId,
            'p_store_id': sid,
            'p_idempotency_key': idempotencyKey,
            'p_bill_number': billNumber,
            'p_payment_mode': paymentMode,
            'p_customer_id': customerId,
            'p_total_paise': totalPaise,
            'p_cash_received_paise': received,
            'p_change_paise': change,
            'p_notes': notes,
            'p_is_demo': isDemo,
            'p_created_at': now.toIso8601String(),
            'p_items': rpcItems,
          },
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

  /// Internal helper to reverse a bill inside an already-open transaction.
  Future<Bill> _reverseInsideTxn(Bill original, String? reason) async {
    final now = _nowUtc();
    final existingReversal = await (_db.select(
      _db.bills,
    )..where((t) => t.reversesBillId.equals(original.id))).getSingleOrNull();
    if (existingReversal != null) return existingReversal;

    final originalItems = await (_db.select(
      _db.billItems,
    )..where((t) => t.billId.equals(original.id))).get();

    final revId = _uuid.v4();
    final revKey = 'reversal-${original.idempotencyKey}';
    final noteText = reason ?? 'Reversal of ${original.billNumber}';

    await _db
        .into(_db.bills)
        .insert(
          BillsCompanion.insert(
            id: revId,
            storeId: original.storeId,
            idempotencyKey: revKey,
            billNumber: 'R-${original.billNumber}',
            status: const Value('reversal'),
            reversesBillId: Value(original.id),
            paymentMode: original.paymentMode,
            customerId: Value(original.customerId),
            totalPaise: -original.totalPaise,
            cashReceivedPaise: Value(-original.cashReceivedPaise),
            changePaise: Value(-original.changePaise),
            notes: Value(noteText),
            isDemo: Value(original.isDemo),
            createdAt: now,
            updatedAt: now,
          ),
        );

    var idx = 0;
    for (final item in originalItems) {
      idx += 1;
      await _db
          .into(_db.billItems)
          .insert(
            BillItemsCompanion.insert(
              id: _uuid.v4(),
              storeId: original.storeId,
              billId: revId,
              productId: Value(item.productId),
              productNameSnapshot: item.productNameSnapshot,
              unitKey: item.unitKey,
              baseQuantity: -item.baseQuantity,
              unitPricePaiseSnapshot: item.unitPricePaiseSnapshot,
              costPricePaiseSnapshot: Value(item.costPricePaiseSnapshot),
              lineTotalPaise: -item.lineTotalPaise,
              createdAt: now,
              updatedAt: now,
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
              updatedAt: Value(now),
            ),
          );
          await _db
              .into(_db.stockMovements)
              .insert(
                StockMovementsCompanion.insert(
                  id: _uuid.v4(),
                  storeId: original.storeId,
                  productId: product.id,
                  idempotencyKey: '$revKey-rsm-$idx',
                  reason: 'reversal',
                  deltaBaseQty: item.baseQuantity,
                  refBillId: Value(revId),
                  createdAt: now,
                  updatedAt: now,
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
          updatedAt: Value(now),
        ),
      );
      await _db
          .into(_db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              id: _uuid.v4(),
              storeId: original.storeId,
              idempotencyKey: 'khata-$revKey',
              customerId: customer.id,
              billId: Value(revId),
              entryType: 'reversal',
              amountDeltaPaise: -original.totalPaise,
              note: Value(noteText),
              isDemo: Value(original.isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );
    }

    if (!original.isDemo) {
      await _enqueueOutbox(
        entityType: 'bill_reversal',
        entityId: revId,
        storeId: original.storeId,
        operation: 'rpc',
        idempotencyKey: 'rev-$revKey',
        now: now,
        payload: {
          'p_store_id': original.storeId,
          'p_original_bill_id': original.id,
          'p_reversal_id': revId,
          'p_idempotency_key': revKey,
          'p_reason': noteText,
          'p_created_at': now.toIso8601String(),
        },
      );
    }

    return (_db.select(
      _db.bills,
    )..where((t) => t.id.equals(revId))).getSingle();
  }

  /// Creates a reversal bill instead of silently deleting the original.
  Future<SavedBillResult> reverseBill(String originalBillId, {String? reason}) {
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

      final revBill = await _reverseInsideTxn(original, reason);
      final revItems = await (_db.select(
        _db.billItems,
      )..where((t) => t.billId.equals(revBill.id))).get();
      return SavedBillResult(
        bill: revBill,
        items: revItems,
        wasDuplicate: false,
      );
    });
  }

  Stream<List<Bill>> watchRecentBills({String? storeId, int limit = 30}) {
    final query = _db.select(_db.bills)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);
    if (storeId != null && storeId.isNotEmpty) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<SavedBillResult?> getBillWithItems(String billId) async {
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
    String? storeId,
    int limit = 50,
  }) {
    final query = _db.select(_db.bills)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);
    if (storeId != null && storeId.isNotEmpty) {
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

  Stream<Set<String>> watchReversedBillIds({String? storeId}) {
    final query = _db.select(_db.bills)
      ..where((t) => t.reversesBillId.isNotNull())
      ..where((t) => t.deletedAt.isNull());
    if (storeId != null && storeId.isNotEmpty) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch().map(
      (rows) => rows.map((r) => r.reversesBillId!).toSet(),
    );
  }

  Future<SavedBillResult> replaceBill({
    required String originalBillId,
    required List<BillItemInput> items,
    required String paymentMode,
    String? customerId,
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

      await _reverseInsideTxn(original, 'Edited ${original.billNumber}');

      final now = _nowUtc();
      final newKey = _uuid.v4();
      final newBillId = _uuid.v4();
      final rawNumber = '${original.billNumber}-E';
      final newBillNumber = rawNumber.length <= 40
          ? rawNumber
          : 'E-${newBillId.substring(0, 8).toUpperCase()}';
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

      await _db
          .into(_db.bills)
          .insert(
            BillsCompanion.insert(
              id: newBillId,
              storeId: original.storeId,
              idempotencyKey: newKey,
              billNumber: newBillNumber,
              status: const Value('completed'),
              paymentMode: paymentMode,
              customerId: Value(customerId),
              totalPaise: totalPaise,
              cashReceivedPaise: Value(received),
              changePaise: Value(change),
              notes: Value(notes ?? 'Updated from ${original.billNumber}'),
              isDemo: Value(original.isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );

      final rpcItems = <Map<String, Object?>>[];
      var idx = 0;
      for (final item in items) {
        idx += 1;
        final itemId = _uuid.v4();
        final movId = _uuid.v4();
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
                updatedAt: Value(now),
              ),
            );
            await _db
                .into(_db.stockMovements)
                .insert(
                  StockMovementsCompanion.insert(
                    id: movId,
                    storeId: original.storeId,
                    productId: prod.id,
                    idempotencyKey: '$newKey-sm-$idx',
                    reason: 'sale',
                    deltaBaseQty: -item.baseQuantity,
                    refBillId: Value(newBillId),
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          }
        }
        final lineTotal = item.lineTotalPaise;
        await _db
            .into(_db.billItems)
            .insert(
              BillItemsCompanion.insert(
                id: itemId,
                storeId: original.storeId,
                billId: newBillId,
                productId: Value(item.productId),
                productNameSnapshot: item.productName,
                unitKey: item.unit.key,
                baseQuantity: item.baseQuantity,
                unitPricePaiseSnapshot: item.unitPricePaise,
                costPricePaiseSnapshot: Value(costSnapshot),
                lineTotalPaise: lineTotal,
                createdAt: now,
                updatedAt: now,
              ),
            );
        rpcItems.add({
          'id': itemId,
          'stock_movement_id': movId,
          'product_id': item.productId,
          'product_name_snapshot': item.productName,
          'unit_key': item.unit.key,
          'base_quantity': item.baseQuantity,
          'unit_price_paise_snapshot': item.unitPricePaise,
          'cost_price_paise_snapshot': costSnapshot,
          'line_total_paise': lineTotal,
        });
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
            updatedAt: Value(now),
          ),
        );
        await _db
            .into(_db.khataEntries)
            .insert(
              KhataEntriesCompanion.insert(
                id: _uuid.v4(),
                storeId: original.storeId,
                idempotencyKey: 'bill-udhaar-$newKey',
                customerId: customerId,
                billId: Value(newBillId),
                entryType: 'udhaar',
                amountDeltaPaise: totalPaise,
                note: Value('Bill $newBillNumber'),
                isDemo: Value(original.isDemo),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      if (!original.isDemo) {
        await _enqueueOutbox(
          entityType: 'bill',
          entityId: newBillId,
          storeId: original.storeId,
          operation: 'rpc',
          idempotencyKey: 'bill-$newKey',
          now: now,
          payload: {
            'p_bill_id': newBillId,
            'p_store_id': original.storeId,
            'p_idempotency_key': newKey,
            'p_bill_number': newBillNumber,
            'p_payment_mode': paymentMode,
            'p_customer_id': customerId,
            'p_total_paise': totalPaise,
            'p_cash_received_paise': received,
            'p_change_paise': change,
            'p_notes': notes ?? 'Updated from ${original.billNumber}',
            'p_is_demo': original.isDemo,
            'p_created_at': now.toIso8601String(),
            'p_items': rpcItems,
          },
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

  Stream<List<Customer>> watchCustomers({String? storeId}) {
    final query = _db.select(_db.customers)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.balanceDuePaise),
        (t) => OrderingTerm.asc(t.name),
      ]);
    if (storeId != null && storeId.isNotEmpty) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<List<Customer>> getCustomers({String? storeId}) async {
    final sid = await _resolveStoreId(storeId);
    return (_db.select(_db.customers)
          ..where((t) => t.storeId.equals(sid))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Stream<Customer?> watchCustomer(String customerId) {
    return (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(customerId))).watchSingleOrNull();
  }

  Future<Customer> findOrCreateCustomer({
    String? storeId,
    required String name,
    String? phone,
    bool isDemo = false,
  }) async {
    final sid = await _resolveStoreId(storeId);
    final existingList = await getCustomers(storeId: sid);
    final matches = matchByName<Customer>(
      query: name,
      items: existingList,
      termsOf: (c) => [c.name],
    );
    if (matches.isNotEmpty) return matches.first;
    return createCustomer(
      storeId: sid,
      name: name,
      phone: phone,
      isDemo: isDemo,
    );
  }

  Future<Customer> createCustomer({
    String? storeId,
    required String name,
    String? phone,
    bool isDemo = false,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationError('Customer name is required', field: 'name');
    }
    final sid = await _resolveStoreId(storeId);
    final cleanPhone = phone?.trim().isEmpty == true ? null : phone?.trim();
    final now = _nowUtc();

    return _db.transaction(() async {
      final dupeRow = await _db
          .customSelect(
            'SELECT id FROM customers WHERE store_id = ? AND LOWER(name) = LOWER(?) AND deleted_at IS NULL LIMIT 1',
            variables: [Variable.withString(sid), Variable.withString(trimmed)],
          )
          .getSingleOrNull();
      if (dupeRow != null) {
        return (_db.select(
          _db.customers,
        )..where((t) => t.id.equals(dupeRow.read<String>('id')))).getSingle();
      }

      final id = _uuid.v4();
      final idemKey = _uuid.v4();
      await _db
          .into(_db.customers)
          .insert(
            CustomersCompanion.insert(
              id: id,
              storeId: sid,
              idempotencyKey: idemKey,
              name: trimmed,
              phone: Value(cleanPhone),
              isDemo: Value(isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (!isDemo) {
        await _enqueueOutbox(
          entityType: 'customer',
          entityId: id,
          storeId: sid,
          operation: 'upsert',
          idempotencyKey: 'cust-$idemKey',
          now: now,
          payload: {
            'id': id,
            'store_id': sid,
            'idempotency_key': idemKey,
            'name': trimmed,
            'phone': cleanPhone,
            'is_demo': isDemo,
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
      return (_db.select(
        _db.customers,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<void> updateCustomer({
    required String id,
    required String name,
    String? phone,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationError('Customer name is required', field: 'name');
    }
    final cleanPhone = phone?.trim().isEmpty == true ? null : phone?.trim();
    final now = _nowUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.customers,
      )..where((t) => t.id.equals(id))).getSingle();
      await (_db.update(_db.customers)..where((t) => t.id.equals(id))).write(
        CustomersCompanion(
          name: Value(trimmed),
          phone: Value(cleanPhone),
          updatedAt: Value(now),
        ),
      );
      if (!existing.isDemo) {
        await _enqueueOutbox(
          entityType: 'customer',
          entityId: id,
          storeId: existing.storeId,
          operation: 'upsert',
          idempotencyKey: 'cust-upd-$id-${now.microsecondsSinceEpoch}',
          now: now,
          payload: {
            'id': id,
            'store_id': existing.storeId,
            'idempotency_key': existing.idempotencyKey,
            'name': trimmed,
            'phone': cleanPhone,
            'is_demo': existing.isDemo,
            'created_at': existing.createdAt.toUtc().toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
    });
  }

  Future<void> softDeleteExpense(String expenseId) async {
    final now = _nowUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.expenses,
      )..where((t) => t.id.equals(expenseId))).getSingleOrNull();
      if (existing == null || existing.deletedAt != null) return;
      await (_db.update(
        _db.expenses,
      )..where((t) => t.id.equals(expenseId))).write(
        ExpensesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      if (!existing.isDemo) {
        await _enqueueOutbox(
          entityType: 'expense',
          entityId: expenseId,
          storeId: existing.storeId,
          operation: 'upsert',
          idempotencyKey: 'exp-del-$expenseId-${now.microsecondsSinceEpoch}',
          now: now,
          payload: {
            'id': expenseId,
            'store_id': existing.storeId,
            'idempotency_key': existing.idempotencyKey,
            'title': existing.title,
            'category': existing.category,
            'amount_paise': existing.amountPaise,
            'is_demo': existing.isDemo,
            'created_at': existing.createdAt.toUtc().toIso8601String(),
            'updated_at': now.toIso8601String(),
            'deleted_at': now.toIso8601String(),
          },
        );
      }
    });
  }

  Future<Expense> updateExpense({
    required String id,
    required String title,
    required int amountPaise,
    required String category,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw const ValidationError('Expense title is required', field: 'title');
    }
    if (amountPaise <= 0) {
      throw const ValidationError(
        'Amount must be greater than zero',
        field: 'amount',
      );
    }
    final now = _nowUtc();
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.expenses,
      )..where((t) => t.id.equals(id))).getSingle();
      await (_db.update(_db.expenses)..where((t) => t.id.equals(id))).write(
        ExpensesCompanion(
          title: Value(cleanTitle),
          category: Value(category),
          amountPaise: Value(amountPaise),
          updatedAt: Value(now),
        ),
      );
      if (!existing.isDemo) {
        await _enqueueOutbox(
          entityType: 'expense',
          entityId: id,
          storeId: existing.storeId,
          operation: 'upsert',
          idempotencyKey: 'exp-upd-$id-${now.microsecondsSinceEpoch}',
          now: now,
          payload: {
            'id': id,
            'store_id': existing.storeId,
            'idempotency_key': existing.idempotencyKey,
            'title': cleanTitle,
            'category': category,
            'amount_paise': amountPaise,
            'is_demo': existing.isDemo,
            'created_at': existing.createdAt.toUtc().toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
      return (_db.select(
        _db.expenses,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<void> recordKhataEntry({
    required String customerId,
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
    final cleanNote = note?.trim().isEmpty == true ? null : note?.trim();
    final now = _nowUtc();

    await _db.transaction(() async {
      final exists = await (_db.select(
        _db.khataEntries,
      )..where((t) => t.idempotencyKey.equals(key))).getSingleOrNull();
      if (exists != null) return;

      final customer = await (_db.select(
        _db.customers,
      )..where((t) => t.id.equals(customerId))).getSingle();
      final entryId = _uuid.v4();

      await (_db.update(
        _db.customers,
      )..where((t) => t.id.equals(customerId))).write(
        CustomersCompanion(
          balanceDuePaise: Value(customer.balanceDuePaise + delta),
          updatedAt: Value(now),
        ),
      );
      await _db
          .into(_db.khataEntries)
          .insert(
            KhataEntriesCompanion.insert(
              id: entryId,
              storeId: customer.storeId,
              idempotencyKey: key,
              customerId: customerId,
              entryType: entryType,
              amountDeltaPaise: delta,
              note: Value(cleanNote),
              isDemo: Value(customer.isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (!customer.isDemo) {
        await _enqueueOutbox(
          entityType: 'khata_entry',
          entityId: entryId,
          storeId: customer.storeId,
          operation: 'rpc',
          idempotencyKey: 'khata-$key',
          now: now,
          payload: {
            'p_entry_id': entryId,
            'p_store_id': customer.storeId,
            'p_idempotency_key': key,
            'p_customer_id': customerId,
            'p_entry_type': entryType,
            'p_amount_delta_paise': delta,
            'p_note': cleanNote,
            'p_is_demo': customer.isDemo,
            'p_created_at': now.toIso8601String(),
          },
        );
      }
    });
  }

  Stream<List<KhataEntry>> watchKhataEntriesForCustomer(String customerId) {
    return (_db.select(_db.khataEntries)
          ..where((t) => t.customerId.equals(customerId))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  // --- Expenses ---

  Stream<List<Expense>> watchExpenses({String? storeId}) {
    final query = _db.select(_db.expenses)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (storeId != null && storeId.isNotEmpty) {
      query.where((t) => t.storeId.equals(storeId));
    }
    return query.watch();
  }

  Future<Expense> addExpense({
    String? storeId,
    required String title,
    required int amountPaise,
    String category = 'Shop',
    bool isDemo = false,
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
    final now = _nowUtc();
    final id = _uuid.v4();
    final idemKey = _uuid.v4();
    final cleanTitle = title.trim();

    return _db.transaction(() async {
      await _db
          .into(_db.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: id,
              storeId: sid,
              idempotencyKey: idemKey,
              title: cleanTitle,
              category: Value(category),
              amountPaise: amountPaise,
              isDemo: Value(isDemo),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (!isDemo) {
        await _enqueueOutbox(
          entityType: 'expense',
          entityId: id,
          storeId: sid,
          operation: 'upsert',
          idempotencyKey: 'exp-$idemKey',
          now: now,
          payload: {
            'id': id,
            'store_id': sid,
            'idempotency_key': idemKey,
            'title': cleanTitle,
            'category': category,
            'amount_paise': amountPaise,
            'is_demo': isDemo,
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
        );
      }
      return (_db.select(
        _db.expenses,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  // --- Outbox & Sync Helpers ---

  Stream<int> watchPendingOutboxCount() {
    return (_db.select(
      _db.outbox,
    )..where((t) => t.syncedAt.isNull())).watch().map((rows) => rows.length);
  }

  Future<List<OutboxData>> getPendingOutbox({int limit = 50}) {
    return (_db.select(_db.outbox)
          ..where((t) => t.syncedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(const CustomExpression<int>('rowid')),
          ])
          ..limit(limit))
        .get();
  }

  Future<void> markOutboxSynced(String outboxId) async {
    await (_db.update(_db.outbox)..where((t) => t.id.equals(outboxId))).write(
      OutboxCompanion(syncedAt: Value(_nowUtc()), lastError: const Value(null)),
    );
  }

  Future<void> recordOutboxFailure(String outboxId, String error) async {
    final row = await (_db.select(
      _db.outbox,
    )..where((t) => t.id.equals(outboxId))).getSingleOrNull();
    if (row == null) return;
    await (_db.update(_db.outbox)..where((t) => t.id.equals(outboxId))).write(
      OutboxCompanion(
        retryCount: Value(row.retryCount + 1),
        lastError: Value(error),
      ),
    );
  }

  Future<void> pruneSyncedOutbox({Duration maxAge = const Duration(days: 7)}) {
    final cutoff = _nowUtc().subtract(maxAge);
    return (_db.delete(_db.outbox)
          ..where((t) => t.syncedAt.isNotNull())
          ..where((t) => t.syncedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  // --- Hisaab ---

  Future<DailyHisaab> getDailyHisaab({String? storeId, DateTime? day}) async {
    final sid = await _resolveStoreId(storeId);
    final localTarget = (day ?? DateTime.now()).toLocal();
    final start = DateTime(
      localTarget.year,
      localTarget.month,
      localTarget.day,
    ).toUtc();
    final end = start.add(const Duration(days: 1));

    final bills =
        await (_db.select(_db.bills)
              ..where((t) => t.storeId.equals(sid))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.createdAt.isBiggerOrEqualValue(start))
              ..where((t) => t.createdAt.isSmallerThanValue(end)))
            .get();
    final todayBillIds = bills.map((b) => b.id).toSet();
    final expenses =
        await (_db.select(_db.expenses)
              ..where((t) => t.storeId.equals(sid))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.createdAt.isBiggerOrEqualValue(start))
              ..where((t) => t.createdAt.isSmallerThanValue(end)))
            .get();
    final products = await getProducts(storeId: sid);
    final reversedIds =
        (await (_db.select(_db.bills)
                  ..where((t) => t.storeId.equals(sid))
                  ..where((t) => t.reversesBillId.isNotNull()))
                .get())
            .map((b) => b.reversesBillId)
            .toSet();

    var totalSales = 0;
    var cash = 0;
    var upi = 0;
    var udhaar = 0;
    var grossMargin = 0;
    var missingCost = false;
    var billCount = 0;

    for (final bill in bills) {
      // Never let a reversal of yesterday's bill pull yesterday's amount into
      // today's sales summary.
      if (bill.status == 'reversal' &&
          !todayBillIds.contains(bill.reversesBillId)) {
        continue;
      }
      if (bill.status == 'completed' && !reversedIds.contains(bill.id)) {
        billCount += 1;
      }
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
