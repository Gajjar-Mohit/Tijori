import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/app_providers.dart';
import '../../core/logging/logger.dart';
import '../../features/onboarding/application/auth_controller.dart';
import '../database/app_database.dart';
import '../repositories/shop_repository.dart';

/// Result returned from a single sync cycle.
class SyncResult {
  const SyncResult({
    required this.pushedCount,
    required this.pulledCount,
    required this.failedCount,
    this.errorMessage,
    this.skipped = false,
  });

  final int pushedCount;
  final int pulledCount;
  final int failedCount;
  final String? errorMessage;
  final bool skipped;

  bool get ok => failedCount == 0 && errorMessage == null;
}

/// Cursor used for paged incremental pulls ordered by `(updated_at, id)`.
class SyncPageCursor {
  const SyncPageCursor({required this.updatedAt, required this.id});

  final DateTime updatedAt;
  final String id;
}

/// Abstract remote transport so sync logic is 100% unit-testable without network.
abstract interface class RemoteSyncAdapter {
  bool get isAuthenticated;

  Future<void> upsertRow({
    required String table,
    required Map<String, Object?> payload,
  });

  Future<void> callRpc({
    required String functionName,
    required Map<String, Object?> params,
  });

  /// Pulls up to [limit] rows strictly after [cursor] (if provided),
  /// ordered ascending by `(updated_at, id)`.
  Future<List<Map<String, dynamic>>> fetchStores({
    SyncPageCursor? cursor,
    int limit = 200,
  });

  Future<List<Map<String, dynamic>>> fetchStoreTable({
    required String table,
    required String storeId,
    required String columns,
    SyncPageCursor? cursor,
    int limit = 200,
  });
}

/// Supabase Data API adapter enforcing explicit column selection and no polling.
class SupabaseSyncAdapter implements RemoteSyncAdapter {
  SupabaseSyncAdapter(this._client);

  final SupabaseClient _client;

  @override
  bool get isAuthenticated => _client.auth.currentUser != null;

  @override
  Future<void> upsertRow({
    required String table,
    required Map<String, Object?> payload,
  }) async {
    await _client.from(table).upsert(payload, onConflict: 'id');
  }

  @override
  Future<void> callRpc({
    required String functionName,
    required Map<String, Object?> params,
  }) async {
    await _client.rpc(functionName, params: params);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchStores({
    SyncPageCursor? cursor,
    int limit = 200,
  }) async {
    var query = _client
        .from('stores')
        .select(
          'id,idempotency_key,name,category,area,is_demo,created_at,updated_at,deleted_at',
        );
    if (cursor != null) {
      final ts = cursor.updatedAt.toUtc().toIso8601String();
      query = query.or(
        'updated_at.gt.$ts,and(updated_at.eq.$ts,id.gt.${cursor.id})',
      );
    }
    final rows = await query
        .order('updated_at', ascending: true)
        .order('id', ascending: true)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchStoreTable({
    required String table,
    required String storeId,
    required String columns,
    SyncPageCursor? cursor,
    int limit = 200,
  }) async {
    var query = _client.from(table).select(columns).eq('store_id', storeId);
    if (cursor != null) {
      final ts = cursor.updatedAt.toUtc().toIso8601String();
      query = query.or(
        'updated_at.gt.$ts,and(updated_at.eq.$ts,id.gt.${cursor.id})',
      );
    }
    final rows = await query
        .order('updated_at', ascending: true)
        .order('id', ascending: true)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }
}

/// Offline-first outbox pusher & cursor-paged incremental puller.
///
/// Conflict rules:
///   - Editable master tables (`stores`, `products`, `customers`, `expenses`):
///     last-write-wins by UTC `updated_at` (server wins ties).
///   - Append-only ledger tables (`bills`, `bill_items`, `stock_entries`,
///     `stock_entry_items`, `stock_movements`, `khata_entries`):
///     never overwritten — merged as insert-or-ignore union by PK/idempotency key.
class SyncService {
  SyncService({
    required this._db,
    required this._repo,
    required this._adapter,
    this._onRefreshSession,
  });

  final AppDatabase _db;
  final ShopRepository _repo;
  final RemoteSyncAdapter? _adapter;
  final Future<bool> Function()? _onRefreshSession;
  bool _running = false;

  static const int _pageSize = 200;

  static const Map<String, String> _rpcMap = {
    'bill': 'upsert_bill_atomic',
    'bill_reversal': 'reverse_bill_atomic',
    'stock_entry': 'save_stock_entry_atomic',
    'khata_entry': 'record_khata_entry_atomic',
    'stock_movement': 'record_stock_movement_atomic',
  };

  static const Map<String, String> _tableMap = {
    'store': 'stores',
    'product': 'products',
    'customer': 'customers',
    'expense': 'expenses',
  };

  /// Runs one push-then-pull sync cycle. Safe to call repeatedly; concurrent
  /// invocations skip cleanly without losing any local data.
  Future<SyncResult> syncNow() async {
    final adapter = _adapter;
    if (adapter == null || !adapter.isAuthenticated) {
      return const SyncResult(
        pushedCount: 0,
        pulledCount: 0,
        failedCount: 0,
        skipped: true,
      );
    }
    if (_running) {
      return const SyncResult(
        pushedCount: 0,
        pulledCount: 0,
        failedCount: 0,
        skipped: true,
      );
    }

    _running = true;
    var pushed = 0;
    var pulled = 0;
    var failed = 0;
    String? lastError;

    try {
      // 1. Push pending outbox items in strict FIFO creation order.
      final pending = await _repo.getPendingOutbox(limit: 100);
      var refreshedOnce = false;
      for (final item in pending) {
        try {
          await _pushOne(adapter, item);
          await _repo.markOutboxSynced(item.id);
          pushed += 1;
        } catch (e) {
          Object failure = e;
          if (!refreshedOnce &&
              _isAuthExpiredError(failure) &&
              _onRefreshSession != null) {
            refreshedOnce = true;
            final ok = await _onRefreshSession();
            if (ok) {
              try {
                await _pushOne(adapter, item);
                await _repo.markOutboxSynced(item.id);
                pushed += 1;
                continue;
              } catch (retryErr) {
                failure = retryErr;
              }
            }
          }
          failed += 1;
          lastError = _friendlySyncError(failure);
          await _repo.recordOutboxFailure(item.id, lastError);
          AppLogger.warn('Sync', 'Outbox item ${item.id} failed: $lastError');
          // Duplicate active name (23505) shouldn't block later independent rows.
          if (_isUniqueViolation(failure)) {
            continue;
          }
          // Stop FIFO push on transient connection/paused/quota/auth failure so
          // dependent items (e.g. bill referencing new product) stay ordered.
          if (_isFatalTransportError(failure)) {
            await _repo.updateSettings(lastSyncError: lastError);
            return SyncResult(
              pushedCount: pushed,
              pulledCount: 0,
              failedCount: failed,
              errorMessage: lastError,
            );
          }
        }
      }

      // 2. Pull stores first (supports fresh-install restore).
      pulled += await _pullStores(adapter);

      // 3. Pull each store's tables incrementally by cursor.
      final stores = await _repo.getStores();
      for (final store in stores) {
        pulled += await _pullStoreData(adapter, store.id);
      }

      // 4. Recompute cached stock & khata balances from append-only ledgers.
      await _repo.recomputeBalancesFromLedgers();

      // 5. Ensure activeStoreId points to a restored store on fresh install.
      final settings = await _repo.getSettings();
      if (stores.isNotEmpty &&
          (settings?.activeStoreId == null ||
              settings!.activeStoreId!.isEmpty)) {
        await _repo.setActiveStore(stores.first);
      }

      // 6. Prune synced outbox rows older than 7 days.
      await _repo.pruneSyncedOutbox();

      await _repo.updateSettings(
        lastSyncAt: DateTime.now().toUtc(),
        lastSyncError: lastError,
        clearLastSyncError: lastError == null,
      );

      return SyncResult(
        pushedCount: pushed,
        pulledCount: pulled,
        failedCount: failed,
        errorMessage: lastError,
      );
    } catch (e) {
      final msg = _friendlySyncError(e);
      AppLogger.warn('Sync', 'Sync cycle aborted: $msg');
      await _repo.updateSettings(lastSyncError: msg);
      return SyncResult(
        pushedCount: pushed,
        pulledCount: pulled,
        failedCount: failed + 1,
        errorMessage: msg,
      );
    } finally {
      _running = false;
    }
  }

  Future<SyncPageCursor?> _loadCursor(String storeId, String entityType) async {
    final row =
        await (_db.select(_db.syncCursors)
              ..where((t) => t.storeId.equals(storeId))
              ..where((t) => t.entityType.equals(entityType)))
            .getSingleOrNull();
    if (row == null) return null;
    return SyncPageCursor(updatedAt: row.lastUpdatedAt.toUtc(), id: row.lastId);
  }

  Future<void> _saveCursor(
    String storeId,
    String entityType,
    DateTime updatedAt,
    String id,
  ) {
    return _db
        .into(_db.syncCursors)
        .insertOnConflictUpdate(
          SyncCursorsCompanion.insert(
            storeId: storeId,
            entityType: entityType,
            lastUpdatedAt: updatedAt.toUtc(),
            lastId: id,
          ),
        );
  }

  DateTime _parseDt(dynamic value) {
    if (value is DateTime) return value.toUtc();
    return DateTime.parse(value as String).toUtc();
  }

  DateTime? _parseNullableDt(dynamic value) {
    if (value == null) return null;
    return _parseDt(value);
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.parse(value.toString());
  }

  int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    return _parseInt(value);
  }

  Future<int> _pullStores(RemoteSyncAdapter adapter) async {
    const scope = '__account__';
    var cursor = await _loadCursor(scope, 'stores');
    var total = 0;

    while (true) {
      final rows = await adapter.fetchStores(cursor: cursor, limit: _pageSize);
      if (rows.isEmpty) break;
      await _db.transaction(() async {
        for (final r in rows) {
          final id = r['id'] as String;
          final remoteUpdated = _parseDt(r['updated_at']);
          final existing = await (_db.select(
            _db.stores,
          )..where((t) => t.id.equals(id))).getSingleOrNull();
          if (existing != null &&
              existing.updatedAt.toUtc().isAfter(remoteUpdated)) {
            continue;
          }
          await _db
              .into(_db.stores)
              .insertOnConflictUpdate(
                StoresCompanion.insert(
                  id: id,
                  idempotencyKey: r['idempotency_key'] as String,
                  name: r['name'] as String,
                  category: Value(r['category'] as String? ?? 'kirana'),
                  area: Value(r['area'] as String?),
                  isDemo: Value(r['is_demo'] as bool? ?? false),
                  createdAt: _parseDt(r['created_at']),
                  updatedAt: remoteUpdated,
                  deletedAt: Value(_parseNullableDt(r['deleted_at'])),
                ),
              );
        }
      });
      total += rows.length;
      final last = rows.last;
      cursor = SyncPageCursor(
        updatedAt: _parseDt(last['updated_at']),
        id: last['id'] as String,
      );
      await _saveCursor(scope, 'stores', cursor.updatedAt, cursor.id);
      if (rows.length < _pageSize) break;
    }
    return total;
  }

  Future<int> _pullStoreData(RemoteSyncAdapter adapter, String storeId) async {
    var count = 0;
    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'products',
      columns: 'id,store_id,idempotency_key,name,aliases,unit_key,selling_price_paise,cost_price_paise,low_stock_threshold_base_qty,is_demo,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        final id = r['id'] as String;
        final remoteUpdated = _parseDt(r['updated_at']);
        final existing = await (_db.select(
          _db.products,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null &&
            existing.updatedAt.toUtc().isAfter(remoteUpdated)) {
          return;
        }
        await _db
            .into(_db.products)
            .insertOnConflictUpdate(
              ProductsCompanion.insert(
                id: id,
                storeId: r['store_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                name: r['name'] as String,
                aliases: Value(r['aliases'] as String? ?? ''),
                unitKey: r['unit_key'] as String,
                sellingPricePaise: _parseInt(r['selling_price_paise']),
                costPricePaise: Value(_parseNullableInt(r['cost_price_paise'])),
                stockBaseQty: Value(existing?.stockBaseQty ?? 0),
                lowStockThresholdBaseQty: Value(
                  _parseInt(r['low_stock_threshold_base_qty']),
                ),
                isDemo: Value(r['is_demo'] as bool? ?? false),
                createdAt: _parseDt(r['created_at']),
                updatedAt: remoteUpdated,
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'customers',
      columns: 'id,store_id,idempotency_key,name,phone,is_demo,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        final id = r['id'] as String;
        final remoteUpdated = _parseDt(r['updated_at']);
        final existing = await (_db.select(
          _db.customers,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null &&
            existing.updatedAt.toUtc().isAfter(remoteUpdated)) {
          return;
        }
        await _db
            .into(_db.customers)
            .insertOnConflictUpdate(
              CustomersCompanion.insert(
                id: id,
                storeId: r['store_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                name: r['name'] as String,
                phone: Value(r['phone'] as String?),
                balanceDuePaise: Value(existing?.balanceDuePaise ?? 0),
                isDemo: Value(r['is_demo'] as bool? ?? false),
                createdAt: _parseDt(r['created_at']),
                updatedAt: remoteUpdated,
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'expenses',
      columns: 'id,store_id,idempotency_key,title,category,amount_paise,is_demo,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        final id = r['id'] as String;
        final remoteUpdated = _parseDt(r['updated_at']);
        final existing = await (_db.select(
          _db.expenses,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null &&
            existing.updatedAt.toUtc().isAfter(remoteUpdated)) {
          return;
        }
        await _db
            .into(_db.expenses)
            .insertOnConflictUpdate(
              ExpensesCompanion.insert(
                id: id,
                storeId: r['store_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                title: r['title'] as String,
                category: Value(r['category'] as String? ?? 'Shop'),
                amountPaise: _parseInt(r['amount_paise']),
                isDemo: Value(r['is_demo'] as bool? ?? false),
                createdAt: _parseDt(r['created_at']),
                updatedAt: remoteUpdated,
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
            );
      },
    );

    // Append-only ledgers: insertOrIgnore (never overwrite history).
    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'bills',
      columns: 'id,store_id,idempotency_key,bill_number,status,reverses_bill_id,payment_mode,customer_id,total_paise,cash_received_paise,change_paise,notes,is_demo,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        await _db
            .into(_db.bills)
            .insert(
              BillsCompanion.insert(
                id: r['id'] as String,
                storeId: r['store_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                billNumber: r['bill_number'] as String,
                status: Value(r['status'] as String? ?? 'completed'),
                reversesBillId: Value(r['reverses_bill_id'] as String?),
                paymentMode: r['payment_mode'] as String,
                customerId: Value(r['customer_id'] as String?),
                totalPaise: _parseInt(r['total_paise']),
                cashReceivedPaise: Value(_parseInt(r['cash_received_paise'])),
                changePaise: Value(_parseInt(r['change_paise'])),
                notes: Value(r['notes'] as String?),
                isDemo: Value(r['is_demo'] as bool? ?? false),
                createdAt: _parseDt(r['created_at']),
                updatedAt: _parseDt(r['updated_at']),
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'bill_items',
      columns: 'id,store_id,bill_id,product_id,product_name_snapshot,unit_key,base_quantity,unit_price_paise_snapshot,cost_price_paise_snapshot,line_total_paise,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        await _db
            .into(_db.billItems)
            .insert(
              BillItemsCompanion.insert(
                id: r['id'] as String,
                storeId: r['store_id'] as String,
                billId: r['bill_id'] as String,
                productId: Value(r['product_id'] as String?),
                productNameSnapshot: r['product_name_snapshot'] as String,
                unitKey: r['unit_key'] as String,
                baseQuantity: _parseInt(r['base_quantity']),
                unitPricePaiseSnapshot: _parseInt(
                  r['unit_price_paise_snapshot'],
                ),
                costPricePaiseSnapshot: Value(
                  _parseNullableInt(r['cost_price_paise_snapshot']),
                ),
                lineTotalPaise: _parseInt(r['line_total_paise']),
                createdAt: _parseDt(r['created_at']),
                updatedAt: _parseDt(r['updated_at']),
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'stock_entries',
      columns: 'id,store_id,idempotency_key,supplier_name,bill_ref,total_cost_paise,is_demo,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        await _db
            .into(_db.stockEntries)
            .insert(
              StockEntriesCompanion.insert(
                id: r['id'] as String,
                storeId: r['store_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                supplierName: r['supplier_name'] as String,
                billRef: Value(r['bill_ref'] as String?),
                totalCostPaise: _parseInt(r['total_cost_paise']),
                isDemo: Value(r['is_demo'] as bool? ?? false),
                createdAt: _parseDt(r['created_at']),
                updatedAt: _parseDt(r['updated_at']),
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'stock_entry_items',
      columns: 'id,store_id,stock_entry_id,product_id,product_name_snapshot,unit_key,base_quantity,unit_cost_paise,line_total_paise,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        await _db
            .into(_db.stockEntryItems)
            .insert(
              StockEntryItemsCompanion.insert(
                id: r['id'] as String,
                storeId: r['store_id'] as String,
                stockEntryId: r['stock_entry_id'] as String,
                productId: r['product_id'] as String,
                productNameSnapshot: r['product_name_snapshot'] as String,
                unitKey: r['unit_key'] as String,
                baseQuantity: _parseInt(r['base_quantity']),
                unitCostPaise: _parseInt(r['unit_cost_paise']),
                lineTotalPaise: _parseInt(r['line_total_paise']),
                createdAt: _parseDt(r['created_at']),
                updatedAt: _parseDt(r['updated_at']),
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'stock_movements',
      columns: 'id,store_id,product_id,idempotency_key,reason,delta_base_qty,ref_bill_id,ref_stock_entry_id,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        await _db
            .into(_db.stockMovements)
            .insert(
              StockMovementsCompanion.insert(
                id: r['id'] as String,
                storeId: r['store_id'] as String,
                productId: r['product_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                reason: r['reason'] as String,
                deltaBaseQty: _parseInt(r['delta_base_qty']),
                refBillId: Value(r['ref_bill_id'] as String?),
                refStockEntryId: Value(r['ref_stock_entry_id'] as String?),
                createdAt: _parseDt(r['created_at']),
                updatedAt: _parseDt(r['updated_at']),
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );

    count += await _pullPaged(
      adapter: adapter,
      storeId: storeId,
      table: 'khata_entries',
      columns: 'id,store_id,idempotency_key,customer_id,bill_id,entry_type,amount_delta_paise,note,is_demo,created_at,updated_at,deleted_at',
      applyRow: (r) async {
        await _db
            .into(_db.khataEntries)
            .insert(
              KhataEntriesCompanion.insert(
                id: r['id'] as String,
                storeId: r['store_id'] as String,
                idempotencyKey: r['idempotency_key'] as String,
                customerId: r['customer_id'] as String,
                billId: Value(r['bill_id'] as String?),
                entryType: r['entry_type'] as String,
                amountDeltaPaise: _parseInt(r['amount_delta_paise']),
                note: Value(r['note'] as String?),
                isDemo: Value(r['is_demo'] as bool? ?? false),
                createdAt: _parseDt(r['created_at']),
                updatedAt: _parseDt(r['updated_at']),
                deletedAt: Value(_parseNullableDt(r['deleted_at'])),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );

    return count;
  }

  Future<int> _pullPaged({
    required RemoteSyncAdapter adapter,
    required String storeId,
    required String table,
    required String columns,
    required Future<void> Function(Map<String, dynamic> row) applyRow,
  }) async {
    var cursor = await _loadCursor(storeId, table);
    var total = 0;

    while (true) {
      final rows = await adapter.fetchStoreTable(
        table: table,
        storeId: storeId,
        columns: columns,
        cursor: cursor,
        limit: _pageSize,
      );
      if (rows.isEmpty) break;
      await _db.transaction(() async {
        for (final r in rows) {
          await applyRow(r);
        }
      });
      total += rows.length;
      final last = rows.last;
      cursor = SyncPageCursor(
        updatedAt: _parseDt(last['updated_at']),
        id: last['id'] as String,
      );
      await _saveCursor(storeId, table, cursor.updatedAt, cursor.id);
      if (rows.length < _pageSize) break;
    }
    return total;
  }

  Future<void> _pushOne(RemoteSyncAdapter adapter, OutboxData item) async {
    final payload = Map<String, Object?>.from(
      jsonDecode(item.payloadJson) as Map,
    );
    if (item.operation == 'rpc') {
      final fn = _rpcMap[item.entityType];
      if (fn == null) {
        throw StateError('Unknown RPC entityType: ${item.entityType}');
      }
      await adapter.callRpc(functionName: fn, params: payload);
    } else {
      final tbl = _tableMap[item.entityType];
      if (tbl == null) {
        throw StateError('Unknown table entityType: ${item.entityType}');
      }
      await adapter.upsertRow(table: tbl, payload: payload);
    }
  }

  static bool _isAuthExpiredError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('pgrst301') ||
        msg.contains('jwt expired') ||
        msg.contains('invalid jwt');
  }

  static bool _isUniqueViolation(Object e) {
    if (e is PostgrestException && e.code == '23505') return true;
    return e.toString().contains('23505');
  }

  static bool _isFatalTransportError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('connection') ||
        msg.contains('timeout') ||
        msg.contains('503') ||
        msg.contains('paused') ||
        msg.contains('quota') ||
        msg.contains('53100') ||
        msg.contains('53200') ||
        msg.contains('jwt');
  }

  static String _friendlySyncError(Object e) {
    if (e is PostgrestException) {
      if (e.code == '53100' || e.code == '53200') {
        return 'Cloud storage limit reached. Export a local backup; nothing was deleted.';
      }
      if (e.code == '42501') {
        return 'Permission denied by cloud policy. Please sign in again.';
      }
      if (e.code == '23505') {
        return 'Duplicate item name in cloud. Rename the duplicate to finish syncing.';
      }
      if (e.code == 'PGRST301') {
        return 'Session expired. Please sign in again to resume syncing.';
      }
      return 'Cloud sync error: ${e.message}';
    }
    final msg = e.toString().toLowerCase();
    if (msg.contains('paused') || msg.contains('503')) {
      return 'Cloud backup is temporarily paused. Your data stays safe on this phone.';
    }
    if (msg.contains('quota') ||
        msg.contains('53100') ||
        msg.contains('53200')) {
      return 'Cloud storage limit reached. Export a local backup; nothing was deleted.';
    }
    if (msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('timeout')) {
      return 'No internet connection. Changes are saved locally and will sync later.';
    }
    return 'Sync paused: $e';
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final auth = ref.watch(authControllerProvider);
  return SyncService(
    db: ref.watch(appDatabaseProvider),
    repo: ref.watch(shopRepositoryProvider),
    adapter: client == null ? null : SupabaseSyncAdapter(client),
    onRefreshSession: client == null ? null : auth.refreshSession,
  );
});
