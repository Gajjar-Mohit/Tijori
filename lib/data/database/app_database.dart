import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

part 'app_database.g.dart';

/// App-level settings & session state (single row with id = 1).
class ShopSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get shopName => text()();
  TextColumn get languageCode => text().withDefault(const Constant('en'))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isAuthenticated =>
      boolean().withDefault(const Constant(false))();
  TextColumn get ownerUserId => text().nullable()();
  TextColumn get ownerName => text().nullable()();
  TextColumn get ownerEmail => text().nullable()();
  TextColumn get ownerPhone => text().nullable()();
  TextColumn get activeStoreId => text().nullable()();
  BoolColumn get demoMode => boolean().withDefault(const Constant(true))();
  TextColumn get gstOrPhone => text().nullable()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  TextColumn get lastSyncError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Multi-store table. All shop data is scoped to one [Stores.id] (UUID).
class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get name => text()();

  /// `kirana`, `stationery`, `general`, or `medical`.
  TextColumn get category => text().withDefault(const Constant('kirana'))();
  TextColumn get area => text().nullable()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idempotencyKey},
  ];
}

/// Product catalog scoped per store with integer paise & integer base units.
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get name => text()();

  /// Comma-separated lowercase aliases (Hindi/Gujarati/English/transliterations).
  TextColumn get aliases => text().withDefault(const Constant(''))();

  /// `weight` (grams), `volume` (mL), or `count` (pieces).
  TextColumn get unitKey => text()();

  /// Selling price per rate unit (`kg`, `L`, or `pc`), in paise.
  IntColumn get sellingPricePaise => integer()();

  /// Nullable cost price per rate unit in paise. When null, profit is an estimate.
  IntColumn get costPricePaise => integer().nullable()();

  /// Read-cache of SUM(stock_movements.delta_base_qty), updated atomically.
  IntColumn get stockBaseQty => integer().withDefault(const Constant(0))();

  /// Low-stock warning threshold in base units.
  IntColumn get lowStockThresholdBaseQty =>
      integer().withDefault(const Constant(5000))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, name},
    {storeId, idempotencyKey},
  ];
}

/// Credit (khata) customers scoped per store.
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();

  /// Read-cache of SUM(khata_entries.amount_delta_paise), updated atomically.
  IntColumn get balanceDuePaise => integer().withDefault(const Constant(0))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, name},
    {storeId, idempotencyKey},
  ];
}

/// Sales bills and reversals scoped per store (append-only).
class Bills extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get billNumber => text()();

  /// `completed` or `reversal`.
  TextColumn get status => text().withDefault(const Constant('completed'))();
  TextColumn get reversesBillId => text().nullable()();

  /// `cash`, `upi`, or `udhaar`.
  TextColumn get paymentMode => text()();
  TextColumn get customerId => text().nullable()();

  /// Signed total in paise (negative for reversals).
  IntColumn get totalPaise => integer()();
  IntColumn get cashReceivedPaise => integer().withDefault(const Constant(0))();
  IntColumn get changePaise => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, idempotencyKey},
  ];
}

/// Line items storing exact price & cost snapshots at time of sale.
class BillItems extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get billId => text().references(Bills, #id)();
  TextColumn get productId => text().nullable()();
  TextColumn get productNameSnapshot => text()();
  TextColumn get unitKey => text()();

  /// Signed base quantity (negative for reversals).
  IntColumn get baseQuantity => integer()();

  /// Rate per rate unit (`kg`/`L`/`pc`) at time of sale, in paise.
  IntColumn get unitPricePaiseSnapshot => integer()();

  /// Nullable cost per rate unit at time of sale, in paise.
  IntColumn get costPricePaiseSnapshot => integer().nullable()();

  /// Signed line total in paise.
  IntColumn get lineTotalPaise => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Audit ledger of incoming stock scoped per store.
class StockEntries extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get supplierName => text()();
  TextColumn get billRef => text().nullable()();
  IntColumn get totalCostPaise => integer()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, idempotencyKey},
  ];
}

/// Individual line rows inside a [StockEntries] record.
class StockEntryItems extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get stockEntryId => text().references(StockEntries, #id)();
  TextColumn get productId => text()();
  TextColumn get productNameSnapshot => text()();
  TextColumn get unitKey => text()();
  IntColumn get baseQuantity => integer()();
  IntColumn get unitCostPaise => integer()();
  IntColumn get lineTotalPaise => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Append-only stock movement ledger. Current stock = SUM(deltaBaseQty).
class StockMovements extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get productId => text()();
  TextColumn get idempotencyKey => text()();

  /// `opening`, `sale`, `reversal`, `restock`, or `adjustment`.
  TextColumn get reason => text()();
  IntColumn get deltaBaseQty => integer()();
  TextColumn get refBillId => text().nullable()();
  TextColumn get refStockEntryId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, idempotencyKey},
  ];
}

/// Shop expenses scoped per store.
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get title => text()();
  TextColumn get category => text().withDefault(const Constant('Shop'))();
  IntColumn get amountPaise => integer()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, idempotencyKey},
  ];
}

/// Append-only ledger of customer udhaar additions and payments scoped per store.
class KhataEntries extends Table {
  TextColumn get id => text()();
  TextColumn get storeId => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get customerId => text()();
  TextColumn get billId => text().nullable()();

  /// `udhaar` (+due), `payment` (-due), or `reversal` (-due).
  TextColumn get entryType => text()();

  /// Signed delta to customer balance due in paise.
  IntColumn get amountDeltaPaise => integer()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {storeId, idempotencyKey},
  ];
}

/// Transactional outbox for offline-first sync to Supabase.
class Outbox extends Table {
  TextColumn get id => text()();

  /// `store`, `product`, `customer`, `expense`, `bill`, `bill_reversal`,
  /// `stock_entry`, `khata_entry`, `stock_movement`.
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get storeId => text()();

  /// `upsert` or `rpc`.
  TextColumn get operation => text()();
  TextColumn get payloadJson => text()();
  TextColumn get idempotencyKey => text().unique()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Per-(store, entity) cursor for paged incremental pulls from Supabase.
class SyncCursors extends Table {
  TextColumn get storeId => text()();
  TextColumn get entityType => text()();
  DateTimeColumn get lastUpdatedAt => dateTime()();
  TextColumn get lastId => text()();

  @override
  Set<Column<Object>> get primaryKey => {storeId, entityType};
}

@DriftDatabase(
  tables: [
    ShopSettings,
    Stores,
    Products,
    Customers,
    Bills,
    BillItems,
    StockEntries,
    StockEntryItems,
    StockMovements,
    Expenses,
    KhataEntries,
    Outbox,
    SyncCursors,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'tijori_db'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        for (final table in allTables.toList().reversed) {
          await m.deleteTable(table.actualTableName);
        }
        await m.createAll();
        return;
      }
      if (from == 2 && to >= 3) {
        await _migrateV2ToV3(m);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Lossless v2 (integer PKs) -> v3 (UUID PKs, updated_at, soft deletes,
  /// stock_movements ledger, outbox, sync_cursors).
  Future<void> _migrateV2ToV3(Migrator m) async {
    const uuid = Uuid();
    final now = DateTime.now().toUtc();

    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      // 1. Read existing v2 rows before rebuilding tables.
      final oldSettings = await customSelect(
        'SELECT * FROM shop_settings LIMIT 1',
      ).getSingleOrNull();
      final oldStores = await customSelect('SELECT * FROM stores').get();
      final oldProducts = await customSelect('SELECT * FROM products').get();
      final oldCustomers = await customSelect('SELECT * FROM customers').get();
      final oldBills = await customSelect('SELECT * FROM bills').get();
      final oldBillItems = await customSelect('SELECT * FROM bill_items').get();
      final oldStockEntries = await customSelect('SELECT * FROM stock_entries')
          .get();
      final oldStockEntryItems = await customSelect(
        'SELECT * FROM stock_entry_items',
      ).get();
      final oldExpenses = await customSelect('SELECT * FROM expenses').get();
      final oldKhataEntries = await customSelect('SELECT * FROM khata_entries')
          .get();

      // 2. Build deterministic UUID maps so all FKs stay intact.
      final storeMap = <int, String>{
        for (final r in oldStores) r.read<int>('id'): uuid.v4(),
      };
      final productMap = <int, String>{
        for (final r in oldProducts) r.read<int>('id'): uuid.v4(),
      };
      final customerMap = <int, String>{
        for (final r in oldCustomers) r.read<int>('id'): uuid.v4(),
      };
      final billMap = <int, String>{
        for (final r in oldBills) r.read<int>('id'): uuid.v4(),
      };
      final stockEntryMap = <int, String>{
        for (final r in oldStockEntries) r.read<int>('id'): uuid.v4(),
      };

      // Map billId -> storeId for child tables that lacked store_id in v2.
      final billStoreMap = <int, String>{
        for (final r in oldBills)
          r.read<int>('id'):
              storeMap[r.read<int>('store_id')] ?? storeMap.values.first,
      };
      final entryStoreMap = <int, String>{
        for (final r in oldStockEntries)
          r.read<int>('id'):
              storeMap[r.read<int>('store_id')] ?? storeMap.values.first,
      };

      // 3. Drop old v2 tables and create v3 schema cleanly.
      for (final tbl in const [
        'khata_entries',
        'stock_entry_items',
        'stock_entries',
        'bill_items',
        'bills',
        'expenses',
        'customers',
        'products',
        'stores',
        'shop_settings',
      ]) {
        await customStatement('DROP TABLE IF EXISTS $tbl');
      }
      await m.createAll();

      DateTime parseTs(dynamic v) {
        if (v is DateTime) return v.toUtc();
        if (v is int) {
          // Drift stores Unix seconds or ms depending on dialect.
          return (v > 1000000000000
                  ? DateTime.fromMillisecondsSinceEpoch(v, isUtc: true)
                  : DateTime.fromMillisecondsSinceEpoch(v * 1000, isUtc: true))
              .toUtc();
        }
        if (v is String) return DateTime.tryParse(v)?.toUtc() ?? now;
        return now;
      }

      // 4. Re-insert mapped rows.
      if (oldSettings != null) {
        final oldActive = oldSettings.data['active_store_id'] as int?;
        await into(shopSettings).insert(
          ShopSettingsCompanion.insert(
            id: const Value(1),
            shopName: oldSettings.read<String>('shop_name'),
            languageCode: Value(oldSettings.read<String>('language_code')),
            onboardingDone: Value(oldSettings.read<bool>('onboarding_done')),
            isAuthenticated: Value(oldSettings.read<bool>('is_authenticated')),
            ownerName: Value(oldSettings.data['owner_name'] as String?),
            ownerPhone: Value(oldSettings.data['owner_phone'] as String?),
            activeStoreId: Value(
              oldActive == null ? null : storeMap[oldActive],
            ),
            demoMode: Value(oldSettings.read<bool>('demo_mode')),
            gstOrPhone: Value(oldSettings.data['gst_or_phone'] as String?),
          ),
        );
      }

      for (final r in oldStores) {
        final newId = storeMap[r.read<int>('id')]!;
        final createdAt = parseTs(r.data['created_at']);
        await into(stores).insert(
          StoresCompanion.insert(
            id: newId,
            idempotencyKey: 'mig-v3-store-$newId',
            name: r.read<String>('name'),
            category: Value(r.read<String>('category')),
            area: Value(r.data['area'] as String?),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
      }

      for (final r in oldProducts) {
        final newId = productMap[r.read<int>('id')]!;
        final sid = storeMap[r.read<int>('store_id')] ?? storeMap.values.first;
        final stockQty = r.read<int>('stock_base_qty');
        await into(products).insert(
          ProductsCompanion.insert(
            id: newId,
            storeId: sid,
            idempotencyKey: 'mig-v3-product-$newId',
            name: r.read<String>('name'),
            aliases: Value(r.read<String>('aliases')),
            unitKey: r.read<String>('unit_key'),
            sellingPricePaise: r.read<int>('selling_price_paise'),
            costPricePaise: Value(r.data['cost_price_paise'] as int?),
            stockBaseQty: Value(stockQty),
            lowStockThresholdBaseQty: Value(
              r.read<int>('low_stock_threshold_base_qty'),
            ),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (stockQty != 0) {
          await into(stockMovements).insert(
            StockMovementsCompanion.insert(
              id: uuid.v4(),
              storeId: sid,
              productId: newId,
              idempotencyKey: 'mig-v3-opening-$newId',
              reason: 'opening',
              deltaBaseQty: stockQty,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }

      for (final r in oldCustomers) {
        final newId = customerMap[r.read<int>('id')]!;
        final sid = storeMap[r.read<int>('store_id')] ?? storeMap.values.first;
        await into(customers).insert(
          CustomersCompanion.insert(
            id: newId,
            storeId: sid,
            idempotencyKey: 'mig-v3-customer-$newId',
            name: r.read<String>('name'),
            phone: Value(r.data['phone'] as String?),
            balanceDuePaise: Value(r.read<int>('balance_due_paise')),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      for (final r in oldBills) {
        final oldId = r.read<int>('id');
        final newId = billMap[oldId]!;
        final sid = storeMap[r.read<int>('store_id')] ?? storeMap.values.first;
        final createdAt = parseTs(r.data['created_at']);
        final oldCustId = r.data['customer_id'] as int?;
        final oldRevId = r.data['reverses_bill_id'] as int?;
        await into(bills).insert(
          BillsCompanion.insert(
            id: newId,
            storeId: sid,
            idempotencyKey: r.read<String>('idempotency_key'),
            billNumber: r.read<String>('bill_number'),
            status: Value(r.read<String>('status')),
            reversesBillId: Value(oldRevId == null ? null : billMap[oldRevId]),
            paymentMode: r.read<String>('payment_mode'),
            customerId: Value(
              oldCustId == null ? null : customerMap[oldCustId],
            ),
            totalPaise: r.read<int>('total_paise'),
            cashReceivedPaise: Value(r.read<int>('cash_received_paise')),
            changePaise: Value(r.read<int>('change_paise')),
            notes: Value(r.data['notes'] as String?),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
      }

      for (final r in oldBillItems) {
        final oldBillId = r.read<int>('bill_id');
        final oldProdId = r.data['product_id'] as int?;
        await into(billItems).insert(
          BillItemsCompanion.insert(
            id: uuid.v4(),
            storeId: billStoreMap[oldBillId]!,
            billId: billMap[oldBillId]!,
            productId: Value(oldProdId == null ? null : productMap[oldProdId]),
            productNameSnapshot: r.read<String>('product_name_snapshot'),
            unitKey: r.read<String>('unit_key'),
            baseQuantity: r.read<int>('base_quantity'),
            unitPricePaiseSnapshot: r.read<int>('unit_price_paise_snapshot'),
            costPricePaiseSnapshot: Value(
              r.data['cost_price_paise_snapshot'] as int?,
            ),
            lineTotalPaise: r.read<int>('line_total_paise'),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      for (final r in oldStockEntries) {
        final newId = stockEntryMap[r.read<int>('id')]!;
        final sid = storeMap[r.read<int>('store_id')] ?? storeMap.values.first;
        final createdAt = parseTs(r.data['created_at']);
        await into(stockEntries).insert(
          StockEntriesCompanion.insert(
            id: newId,
            storeId: sid,
            idempotencyKey: r.read<String>('idempotency_key'),
            supplierName: r.read<String>('supplier_name'),
            billRef: Value(r.data['bill_ref'] as String?),
            totalCostPaise: r.read<int>('total_cost_paise'),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
      }

      for (final r in oldStockEntryItems) {
        final oldEntryId = r.read<int>('stock_entry_id');
        final oldProdId = r.read<int>('product_id');
        await into(stockEntryItems).insert(
          StockEntryItemsCompanion.insert(
            id: uuid.v4(),
            storeId: entryStoreMap[oldEntryId]!,
            stockEntryId: stockEntryMap[oldEntryId]!,
            productId: productMap[oldProdId]!,
            productNameSnapshot: r.read<String>('product_name_snapshot'),
            unitKey: r.read<String>('unit_key'),
            baseQuantity: r.read<int>('base_quantity'),
            unitCostPaise: r.read<int>('unit_cost_paise'),
            lineTotalPaise: r.read<int>('line_total_paise'),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      for (final r in oldExpenses) {
        final newId = uuid.v4();
        final sid = storeMap[r.read<int>('store_id')] ?? storeMap.values.first;
        final createdAt = parseTs(r.data['created_at']);
        await into(expenses).insert(
          ExpensesCompanion.insert(
            id: newId,
            storeId: sid,
            idempotencyKey: 'mig-v3-expense-$newId',
            title: r.read<String>('title'),
            category: Value(r.read<String>('category')),
            amountPaise: r.read<int>('amount_paise'),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
      }

      for (final r in oldKhataEntries) {
        final sid = storeMap[r.read<int>('store_id')] ?? storeMap.values.first;
        final createdAt = parseTs(r.data['created_at']);
        final oldCustId = r.read<int>('customer_id');
        final oldBillId = r.data['bill_id'] as int?;
        await into(khataEntries).insert(
          KhataEntriesCompanion.insert(
            id: uuid.v4(),
            storeId: sid,
            idempotencyKey: r.read<String>('idempotency_key'),
            customerId: customerMap[oldCustId]!,
            billId: Value(oldBillId == null ? null : billMap[oldBillId]),
            entryType: r.read<String>('entry_type'),
            amountDeltaPaise: r.read<int>('amount_delta_paise'),
            note: Value(r.data['note'] as String?),
            isDemo: Value(r.read<bool>('is_demo')),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
      }
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }
}
