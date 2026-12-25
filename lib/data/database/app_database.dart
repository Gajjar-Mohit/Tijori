import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// App-level settings (single row with id = 1).
class ShopSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get shopName => text()();
  TextColumn get languageCode => text().withDefault(const Constant('en'))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get demoMode => boolean().withDefault(const Constant(true))();
  TextColumn get gstOrPhone => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Product catalog with integer paise prices and integer base-unit stock.
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();

  /// Comma-separated lowercase aliases (Hindi/Gujarati/English/transliterations).
  TextColumn get aliases => text().withDefault(const Constant(''))();

  /// `weight` (grams), `volume` (mL), or `count` (pieces).
  TextColumn get unitKey => text()();

  /// Selling price per rate unit (`kg`, `L`, or `pc`), in paise.
  IntColumn get sellingPricePaise => integer()();

  /// Nullable cost price per rate unit in paise. When null, profit is an estimate.
  IntColumn get costPricePaise => integer().nullable()();

  /// Current stock in base units (grams, mL, or pieces).
  IntColumn get stockBaseQty => integer().withDefault(const Constant(0))();

  /// Low-stock warning threshold in base units.
  IntColumn get lowStockThresholdBaseQty =>
      integer().withDefault(const Constant(5000))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
}

/// Credit (khata) customers.
class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get phone => text().nullable()();

  /// Running balance due by customer in paise (>0 means customer owes shop).
  IntColumn get balanceDuePaise => integer().withDefault(const Constant(0))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
}

/// Sales bills and reversals.
///
/// Never silently deleted: corrections create a reversal bill referencing
/// [reversesBillId]. [idempotencyKey] prevents duplicate saves on retry/double tap.
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get billNumber => text()();

  /// `completed` or `reversal`.
  TextColumn get status => text().withDefault(const Constant('completed'))();
  IntColumn get reversesBillId => integer().nullable()();

  /// `cash`, `upi`, or `udhaar`.
  TextColumn get paymentMode => text()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();

  /// Signed total in paise (negative for reversals).
  IntColumn get totalPaise => integer()();
  IntColumn get cashReceivedPaise => integer().withDefault(const Constant(0))();
  IntColumn get changePaise => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Line items storing exact price & cost snapshots at time of sale.
class BillItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId => integer().references(Bills, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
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
}

/// Audit ledger of incoming stock (e.g. supplier bills) and reversals.
class StockEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get supplierName => text()();
  TextColumn get billRef => text().nullable()();
  IntColumn get totalCostPaise => integer()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Individual line rows inside a [StockEntries] record.
class StockEntryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get stockEntryId => integer().references(StockEntries, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get productNameSnapshot => text()();
  TextColumn get unitKey => text()();
  IntColumn get baseQuantity => integer()();
  IntColumn get unitCostPaise => integer()();
  IntColumn get lineTotalPaise => integer()();
}

/// Shop expenses (chai, transport, electricity, wages, etc.).
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get category => text().withDefault(const Constant('Shop'))();
  IntColumn get amountPaise => integer()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Append-only ledger of customer udhaar additions and payments.
class KhataEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  IntColumn get customerId => integer().references(Customers, #id)();
  IntColumn get billId => integer().nullable().references(Bills, #id)();

  /// `udhaar` (+due), `payment` (-due), or `reversal` (-due).
  TextColumn get entryType => text()();

  /// Signed delta to customer balance due in paise.
  IntColumn get amountDeltaPaise => integer()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(
  tables: [
    ShopSettings,
    Products,
    Customers,
    Bills,
    BillItems,
    StockEntries,
    StockEntryItems,
    Expenses,
    KhataEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'tijori_db'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
