import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/database/seed_data.dart';
import 'package:tijori/data/repositories/shop_repository.dart';
import 'package:tijori/data/sync/sync_service.dart';

class _FakeRemoteAdapter implements RemoteSyncAdapter {
  _FakeRemoteAdapter();

  @override
  bool isAuthenticated = true;

  bool failPaused = false;
  bool failQuota = false;

  final List<Map<String, Object?>> upserts = [];
  final List<Map<String, Object?>> rpcs = [];
  final Set<String> seenRpcKeys = {};

  final Map<String, List<Map<String, dynamic>>> remoteStores = {};
  final Map<String, List<Map<String, dynamic>>> remoteRows = {};

  @override
  Future<void> upsertRow({
    required String table,
    required Map<String, Object?> payload,
  }) async {
    if (failPaused) throw Exception('HTTP 503: project is paused');
    if (failQuota) throw Exception('ERROR 53100: disk full / quota exceeded');
    upserts.add({'table': table, ...payload});
    final list = remoteRows.putIfAbsent(table, () => []);
    final id = payload['id'] as String;
    list.removeWhere((r) => r['id'] == id);
    list.add({
      ...payload,
      'created_at':
          payload['created_at'] ?? DateTime.now().toUtc().toIso8601String(),
      'updated_at':
          payload['updated_at'] ?? DateTime.now().toUtc().toIso8601String(),
      'deleted_at': payload['deleted_at'],
    });
  }

  @override
  Future<void> callRpc({
    required String functionName,
    required Map<String, Object?> params,
  }) async {
    if (failPaused) throw Exception('HTTP 503: project is paused');
    if (failQuota) throw Exception('ERROR 53100: disk full / quota exceeded');
    final key = params['p_idempotency_key'] as String? ?? '';
    if (seenRpcKeys.contains(key)) {
      // Simulate server-side idempotency returning existing row without duplicating.
      return;
    }
    seenRpcKeys.add(key);
    rpcs.add({'fn': functionName, ...params});
  }

  @override
  Future<List<Map<String, dynamic>>> fetchStores({
    SyncPageCursor? cursor,
    int limit = 200,
  }) async {
    if (failPaused) throw Exception('HTTP 503: project is paused');
    final all = List<Map<String, dynamic>>.from(
      remoteStores['all'] ?? const [],
    );
    return _afterCursor(all, cursor, limit);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchStoreTable({
    required String table,
    required String storeId,
    required String columns,
    SyncPageCursor? cursor,
    int limit = 200,
  }) async {
    final all = (remoteRows[table] ?? const [])
        .where((r) => r['store_id'] == storeId)
        .toList();
    return _afterCursor(all, cursor, limit);
  }

  List<Map<String, dynamic>> _afterCursor(
    List<Map<String, dynamic>> rows,
    SyncPageCursor? cursor,
    int limit,
  ) {
    rows.sort((a, b) {
      final ta = DateTime.parse(a['updated_at'] as String).toUtc();
      final tb = DateTime.parse(b['updated_at'] as String).toUtc();
      final cmp = ta.compareTo(tb);
      if (cmp != 0) return cmp;
      return (a['id'] as String).compareTo(b['id'] as String);
    });
    final filtered = cursor == null
        ? rows
        : rows.where((r) {
            final t = DateTime.parse(r['updated_at'] as String).toUtc();
            if (t.isAfter(cursor.updatedAt)) return true;
            if (t.isAtSameMomentAs(cursor.updatedAt)) {
              return (r['id'] as String).compareTo(cursor.id) > 0;
            }
            return false;
          }).toList();
    return filtered.take(limit).toList();
  }
}

void main() {
  late AppDatabase db;
  late ShopRepository repo;
  late _FakeRemoteAdapter remote;
  late SyncService sync;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = ShopRepository(db);
    remote = _FakeRemoteAdapter();
    sync = SyncService(db: db, repo: repo, adapter: remote);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'offline mutations queue atomically in outbox and sync cleanly FIFO',
    () async {
      final store = await repo.createStore(
        name: 'My Real Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      final aata = await repo.upsertProduct(
        storeId: store.id,
        name: 'Aata',
        unit: MeasureUnit.weight,
        sellingPricePaise: 4200,
        stockBaseQty: 10000,
      );
      await repo.saveBill(
        storeId: store.id,
        idempotencyKey: 'offline-bill-1',
        paymentMode: 'cash',
        items: [
          BillItemInput(
            productId: aata.id,
            productName: 'Aata',
            unit: MeasureUnit.weight,
            baseQuantity: 2000,
            unitPricePaise: 4200,
          ),
        ],
      );

      final pendingBefore = await repo.getPendingOutbox();
      expect(
        pendingBefore.length,
        4,
      ); // store, product, opening stock movement, bill

      final res = await sync.syncNow();
      expect(res.ok, isTrue);
      expect(res.pushedCount, 4);
      expect(await repo.getPendingOutbox(), isEmpty);
      expect(remote.rpcs.any((r) => r['fn'] == 'upsert_bill_atomic'), isTrue);

      // Repeating sync is a no-op (zero duplicate RPCs).
      final res2 = await sync.syncNow();
      expect(res2.ok, isTrue);
      expect(res2.pushedCount, 0);
    },
  );

  test(
    'paused project and full quota preserve local data with friendly errors',
    () async {
      final store = await repo.createStore(
        name: 'Safe Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      remote.failPaused = true;
      final pausedRes = await sync.syncNow();
      expect(pausedRes.ok, isFalse);
      expect(pausedRes.errorMessage, contains('paused'));
      expect((await repo.getStores()).single.id, store.id);
      expect((await repo.getPendingOutbox()).length, 1);

      remote.failPaused = false;
      remote.failQuota = true;
      final quotaRes = await sync.syncNow();
      expect(quotaRes.ok, isFalse);
      expect(quotaRes.errorMessage, contains('storage limit'));
      expect((await repo.getStores()).single.id, store.id);
    },
  );

  test(
    'master record LWW by updated_at and fresh-install restore works',
    () async {
      final now = DateTime.utc(2026, 6, 1, 10, 0);
      remote.remoteStores['all'] = [
        {
          'id': 'store-remote-1',
          'idempotency_key': 'sk-1',
          'name': 'Restored Shop',
          'category': 'kirana',
          'area': 'Surat',
          'is_demo': false,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'deleted_at': null,
        },
      ];
      remote.remoteRows['products'] = [
        {
          'id': 'prod-remote-1',
          'store_id': 'store-remote-1',
          'idempotency_key': 'pk-1',
          'name': 'Rice',
          'aliases': 'chawal',
          'unit_key': 'weight',
          'selling_price_paise': 6000,
          'cost_price_paise': 5000,
          'low_stock_threshold_base_qty': 5000,
          'is_demo': false,
          'created_at': now.toIso8601String(),
          'updated_at': now.add(const Duration(minutes: 5)).toIso8601String(),
          'deleted_at': null,
        },
      ];
      remote.remoteRows['stock_movements'] = [
        {
          'id': 'mov-remote-1',
          'store_id': 'store-remote-1',
          'product_id': 'prod-remote-1',
          'idempotency_key': 'mk-1',
          'reason': 'opening',
          'delta_base_qty': 15000,
          'ref_bill_id': null,
          'ref_stock_entry_id': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'deleted_at': null,
        },
      ];

      final res = await sync.syncNow();
      expect(res.ok, isTrue);
      final stores = await repo.getStores();
      expect(stores.single.name, 'Restored Shop');
      final products = await repo.getProducts(storeId: 'store-remote-1');
      expect(products.single.name, 'Rice');
      // Balance recomputed directly from restored stock_movements ledger!
      expect(products.single.stockBaseQty, 15000);

      // Account sign-out wipes local user-scoped data so accounts never mix.
      await repo.signOut(clearLocalData: true);
      expect(await repo.getStores(), isEmpty);
      expect(await repo.getProducts(storeId: 'store-remote-1'), isEmpty);
    },
  );

  test('demo-to-real sign-in clears demo rows and real starter items queue for sync', () async {
    await SeedData.resetAndSeed(db, markOnboardingDone: true);
    expect(await repo.getStores(), isNotEmpty);

    // Real Supabase sign-in clears demo seed data while keeping language & onboarding.
    await repo.signIn(userId: 'auth-user-123', email: 'owner@shop.com');
    expect(await repo.getStores(), isEmpty);
    final settings = await repo.getSettings();
    expect(settings?.ownerUserId, 'auth-user-123');
    expect(settings?.demoMode, isFalse);
    expect(settings?.activeStoreId, isNull);

    // Creating a real store with starter items enqueues store + products + opening stock.
    final store = await repo.createStore(
      name: 'Patel Kirana',
      category: 'kirana',
      seedStarterItems: true,
    );
    final products = await repo.getProducts(storeId: store.id);
    expect(products.length, 3);
    expect(products.every((p) => !p.isDemo), isTrue);

    final pending = await repo.getPendingOutbox();
    // 1 store + 3 starter products + 3 opening stock movements = 7 outbox items.
    expect(pending.length, 7);
    final res = await sync.syncNow();
    expect(res.ok, isTrue);
    expect(res.pushedCount, 7);
  });

  test('store rename, soft deletes, edits, and case-insensitive dedupe sync cleanly', () async {
    final store = await repo.createStore(
      name: 'Alpha Kirana',
      category: 'kirana',
      seedStarterItems: false,
    );
    await repo.updateStore(storeId: store.id, name: 'Beta Kirana');
    expect((await repo.getStores()).single.name, 'Beta Kirana');
    expect((await repo.getSettings())?.shopName, 'Beta Kirana');

    final p1 = await repo.upsertProduct(
      storeId: store.id,
      name: 'Aata',
      unit: MeasureUnit.weight,
      sellingPricePaise: 4200,
    );
    // Case-insensitive duplicate updates existing product instead of throwing 23505.
    final p2 = await repo.upsertProduct(
      storeId: store.id,
      name: 'aata',
      unit: MeasureUnit.weight,
      sellingPricePaise: 4400,
    );
    expect(p2.id, p1.id);
    expect(p2.sellingPricePaise, 4400);

    await repo.softDeleteProduct(p1.id);
    expect(await repo.getProducts(storeId: store.id), isEmpty);

    final c1 = await repo.createCustomer(storeId: store.id, name: 'Mohan');
    final c2 = await repo.createCustomer(storeId: store.id, name: 'mohan');
    expect(c2.id, c1.id);
    await repo.updateCustomer(id: c1.id, name: 'Mohanlal', phone: '9999999999');

    final e = await repo.addExpense(
      storeId: store.id,
      title: 'Tea',
      amountPaise: 2000,
    );
    await repo.updateExpense(
      id: e.id,
      title: 'Chai',
      amountPaise: 3000,
      category: 'Shop',
    );
    await repo.softDeleteExpense(e.id);

    final res = await sync.syncNow();
    expect(res.ok, isTrue);
    expect(await repo.getPendingOutbox(), isEmpty);
    final remoteProducts = remote.remoteRows['products'] ?? [];
    expect(remoteProducts.single['deleted_at'], isNotNull);
    final remoteExpenses = remote.remoteRows['expenses'] ?? [];
    expect(remoteExpenses.single['deleted_at'], isNotNull);
    final remoteStores = remote.remoteRows['stores'] ?? [];
    expect(remoteStores.single['name'], 'Beta Kirana');
    final remoteCustomers = remote.remoteRows['customers'] ?? [];
    expect(remoteCustomers.single['name'], 'Mohanlal');
  });

  test(
    'sync refreshes session once on expired JWT and retries cleanly',
    () async {
      var refreshCalls = 0;
      var expiredOnce = true;
      final retryingAdapter = _JwtOnceAdapter(
        onCheck: () {
          if (expiredOnce) {
            expiredOnce = false;
            throw Exception('PGRST301: JWT expired');
          }
        },
      );
      final retryingSync = SyncService(
        db: db,
        repo: repo,
        adapter: retryingAdapter,
        onRefreshSession: () async {
          refreshCalls += 1;
          return true;
        },
      );

      await repo.createStore(
        name: 'Refresh Shop',
        category: 'kirana',
        seedStarterItems: false,
      );
      final res = await retryingSync.syncNow();
      expect(res.ok, isTrue);
      expect(refreshCalls, 1);
      expect(res.pushedCount, 1);
    },
  );
}

class _JwtOnceAdapter extends _FakeRemoteAdapter {
  _JwtOnceAdapter({required this.onCheck});

  final void Function() onCheck;

  @override
  Future<void> upsertRow({
    required String table,
    required Map<String, Object?> payload,
  }) async {
    onCheck();
    return super.upsertRow(table: table, payload: payload);
  }
}
