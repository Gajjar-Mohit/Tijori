import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/data/database/app_database.dart';

void main() {
  test(
    'migrates Drift v2 integer schema to v3 UUID schema losslessly',
    () async {
      final tmpDir = await Directory.systemTemp.createTemp('tijori_mig_test_');
      final dbFile = File('${tmpDir.path}/tijori_v2.sqlite');
      addTearDown(() async {
        if (await tmpDir.exists()) {
          await tmpDir.delete(recursive: true);
        }
      });

      // 1. Seed a real v2 SQLite database with user_version = 2.
      final v2Db = NativeDatabase(
        dbFile,
        setup: (rawDb) {
          rawDb.execute('''
          CREATE TABLE shop_settings (
            id INTEGER NOT NULL PRIMARY KEY,
            shop_name TEXT NOT NULL,
            language_code TEXT NOT NULL DEFAULT 'en',
            onboarding_done INTEGER NOT NULL DEFAULT 0,
            is_authenticated INTEGER NOT NULL DEFAULT 0,
            owner_name TEXT,
            owner_phone TEXT,
            active_store_id INTEGER,
            demo_mode INTEGER NOT NULL DEFAULT 1,
            gst_or_phone TEXT
          );
          CREATE TABLE stores (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'kirana',
            area TEXT,
            is_demo INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          );
          CREATE TABLE products (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            store_id INTEGER NOT NULL DEFAULT 1,
            name TEXT NOT NULL,
            aliases TEXT NOT NULL DEFAULT '',
            unit_key TEXT NOT NULL,
            selling_price_paise INTEGER NOT NULL,
            cost_price_paise INTEGER,
            stock_base_qty INTEGER NOT NULL DEFAULT 0,
            low_stock_threshold_base_qty INTEGER NOT NULL DEFAULT 5000,
            is_demo INTEGER NOT NULL DEFAULT 0
          );
          CREATE TABLE customers (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            store_id INTEGER NOT NULL DEFAULT 1,
            name TEXT NOT NULL,
            phone TEXT,
            balance_due_paise INTEGER NOT NULL DEFAULT 0,
            is_demo INTEGER NOT NULL DEFAULT 0
          );
          CREATE TABLE bills (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            store_id INTEGER NOT NULL DEFAULT 1,
            idempotency_key TEXT NOT NULL UNIQUE,
            bill_number TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'completed',
            reverses_bill_id INTEGER,
            payment_mode TEXT NOT NULL,
            customer_id INTEGER,
            total_paise INTEGER NOT NULL,
            cash_received_paise INTEGER NOT NULL DEFAULT 0,
            change_paise INTEGER NOT NULL DEFAULT 0,
            notes TEXT,
            is_demo INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          );
          CREATE TABLE bill_items (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            bill_id INTEGER NOT NULL,
            product_id INTEGER,
            product_name_snapshot TEXT NOT NULL,
            unit_key TEXT NOT NULL,
            base_quantity INTEGER NOT NULL,
            unit_price_paise_snapshot INTEGER NOT NULL,
            cost_price_paise_snapshot INTEGER,
            line_total_paise INTEGER NOT NULL
          );
          CREATE TABLE stock_entries (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            store_id INTEGER NOT NULL DEFAULT 1,
            idempotency_key TEXT NOT NULL UNIQUE,
            supplier_name TEXT NOT NULL,
            bill_ref TEXT,
            total_cost_paise INTEGER NOT NULL,
            is_demo INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          );
          CREATE TABLE stock_entry_items (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            stock_entry_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            product_name_snapshot TEXT NOT NULL,
            unit_key TEXT NOT NULL,
            base_quantity INTEGER NOT NULL,
            unit_cost_paise INTEGER NOT NULL,
            line_total_paise INTEGER NOT NULL
          );
          CREATE TABLE expenses (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            store_id INTEGER NOT NULL DEFAULT 1,
            title TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'Shop',
            amount_paise INTEGER NOT NULL,
            is_demo INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          );
          CREATE TABLE khata_entries (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            store_id INTEGER NOT NULL DEFAULT 1,
            idempotency_key TEXT NOT NULL UNIQUE,
            customer_id INTEGER NOT NULL,
            bill_id INTEGER,
            entry_type TEXT NOT NULL,
            amount_delta_paise INTEGER NOT NULL,
            note TEXT,
            is_demo INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          );
          INSERT INTO stores (id, name, category, area, is_demo, created_at)
            VALUES (1, 'Legacy Kirana', 'kirana', 'Pune', 0, 1735000000);
          INSERT INTO shop_settings (id, shop_name, language_code, onboarding_done, is_authenticated, active_store_id, demo_mode)
            VALUES (1, 'Legacy Kirana', 'hi', 1, 1, 1, 0);
          INSERT INTO products (id, store_id, name, unit_key, selling_price_paise, cost_price_paise, stock_base_qty, is_demo)
            VALUES (10, 1, 'Aata', 'weight', 4200, 3800, 25000, 0);
          INSERT INTO customers (id, store_id, name, balance_due_paise, is_demo)
            VALUES (20, 1, 'Suresh', 8400, 0);
          INSERT INTO bills (id, store_id, idempotency_key, bill_number, status, payment_mode, customer_id, total_paise, is_demo, created_at)
            VALUES (30, 1, 'legacy-bill-1', 'T-001', 'completed', 'udhaar', 20, 8400, 0, 1735000100);
          INSERT INTO bill_items (id, bill_id, product_id, product_name_snapshot, unit_key, base_quantity, unit_price_paise_snapshot, cost_price_paise_snapshot, line_total_paise)
            VALUES (40, 30, 10, 'Aata', 'weight', 2000, 4200, 3800, 8400);
          INSERT INTO khata_entries (id, store_id, idempotency_key, customer_id, bill_id, entry_type, amount_delta_paise, note, is_demo, created_at)
            VALUES (50, 1, 'legacy-k-1', 20, 30, 'udhaar', 8400, 'Bill T-001', 0, 1735000100);
          INSERT INTO expenses (id, store_id, title, category, amount_paise, is_demo, created_at)
            VALUES (60, 1, 'Chai', 'Shop', 2000, 0, 1735000200);
          PRAGMA user_version = 2;
        ''');
        },
      );
      await v2Db.ensureOpen(_NoopUser());
      await v2Db.close();

      // 2. Open with AppDatabase v3 and verify lossless migration.
      final db = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db.close);

      final settings = await db.select(db.shopSettings).getSingle();
      final stores = await db.select(db.stores).get();
      final products = await db.select(db.products).get();
      final customers = await db.select(db.customers).get();
      final bills = await db.select(db.bills).get();
      final billItems = await db.select(db.billItems).get();
      final khata = await db.select(db.khataEntries).get();
      final expenses = await db.select(db.expenses).get();
      final movements = await db.select(db.stockMovements).get();

      expect(stores.single.name, 'Legacy Kirana');
      expect(stores.single.id, contains('-')); // UUID PK
      expect(settings.languageCode, 'hi');
      expect(settings.activeStoreId, stores.single.id);

      expect(products.single.name, 'Aata');
      expect(products.single.storeId, stores.single.id);
      expect(products.single.stockBaseQty, 25000);

      // Opening movement preserves exact stock balance!
      expect(movements.single.productId, products.single.id);
      expect(movements.single.reason, 'opening');
      expect(movements.single.deltaBaseQty, 25000);

      expect(customers.single.name, 'Suresh');
      expect(customers.single.balanceDuePaise, 8400);

      expect(bills.single.idempotencyKey, 'legacy-bill-1');
      expect(bills.single.customerId, customers.single.id);
      expect(billItems.single.billId, bills.single.id);
      expect(billItems.single.productId, products.single.id);

      expect(khata.single.customerId, customers.single.id);
      expect(khata.single.billId, bills.single.id);
      expect(expenses.single.title, 'Chai');
    },
  );
}

class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 2;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
