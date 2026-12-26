import 'package:drift/drift.dart';

import '../../core/hisaab/day_report.dart';
import '../../core/units/units.dart';
import '../database/app_database.dart';
import 'shop_repository.dart';

/// Collects one local day of activity for a store.
Future<DayReport> loadDayReport(
  AppDatabase db,
  ShopRepository repo, {
  required String storeId,
  DateTime? day,
}) async {
  final local = (day ?? DateTime.now()).toLocal();
  final start = DateTime(local.year, local.month, local.day);
  final end = DateTime(local.year, local.month, local.day + 1);
  bool today(DateTime t) {
    final lt = t.toLocal();
    return !lt.isBefore(start) && lt.isBefore(end);
  }

  final hisaab = await repo.getDailyHisaab(storeId: storeId, day: day);
  final products = await (db.select(
    db.products,
  )..where((t) => t.storeId.equals(storeId))).get();
  final customers = await (db.select(
    db.customers,
  )..where((t) => t.storeId.equals(storeId))).get();
  final productById = {for (final p in products) p.id: p};
  final customerName = {for (final c in customers) c.id: c.name};

  final bills =
      (await (db.select(db.bills)
                ..where((t) => t.storeId.equals(storeId))
                ..where((t) => t.deletedAt.isNull()))
              .get())
          .where((b) => today(b.createdAt))
          .toList();
  final todayBillIds = bills.map((b) => b.id).toSet();
  // Exclude reversals whose original bill was created on a previous day so
  // yesterday's activity never leaks into today's summary.
  final todayBillsOnly = bills
      .where(
        (b) =>
            b.status != 'reversal' || todayBillIds.contains(b.reversesBillId),
      )
      .toList();

  final sold = <String, ItemTotal>{};
  for (final bill in todayBillsOnly) {
    final items = await (db.select(
      db.billItems,
    )..where((t) => t.billId.equals(bill.id))).get();
    for (final item in items) {
      final key = '${item.productNameSnapshot}|${item.unitKey}';
      sold[key] = ItemTotal(
        item.productNameSnapshot,
        (sold[key]?.baseQuantity ?? 0) + item.baseQuantity,
        MeasureUnit.fromKey(item.unitKey),
      );
    }
  }

  final khata =
      (await (db.select(db.khataEntries)
                ..where((t) => t.storeId.equals(storeId))
                ..where((t) => t.deletedAt.isNull()))
              .get())
          .where((k) => today(k.createdAt));
  final given = <String, int>{};
  final paid = <String, int>{};
  for (final k in khata) {
    final name = customerName[k.customerId] ?? '?';
    if (k.entryType == 'payment') {
      paid[name] = (paid[name] ?? 0) - k.amountDeltaPaise;
    } else {
      given[name] = (given[name] ?? 0) + k.amountDeltaPaise;
    }
  }

  final purchases = <String, int>{};
  final entries =
      await (db.select(db.stockEntries)
            ..where((t) => t.storeId.equals(storeId))
            ..where((t) => t.deletedAt.isNull()))
          .get();
  for (final e in entries.where((e) => today(e.createdAt))) {
    purchases[e.supplierName] =
        (purchases[e.supplierName] ?? 0) + e.totalCostPaise;
  }

  final added = <String, int>{};
  final movements =
      (await (db.select(db.stockMovements)
                ..where((t) => t.storeId.equals(storeId))
                ..where((t) => t.deletedAt.isNull()))
              .get())
          .where((m) => today(m.createdAt))
          .where((m) => m.reason == 'restock' || m.reason == 'adjustment');
  for (final m in movements) {
    added[m.productId] = (added[m.productId] ?? 0) + m.deltaBaseQty;
  }

  final expenses =
      (await (db.select(db.expenses)
                ..where((t) => t.storeId.equals(storeId))
                ..where((t) => t.deletedAt.isNull()))
              .get())
          .where((e) => today(e.createdAt));

  final reversals = todayBillsOnly.where((b) => b.status == 'reversal');
  final edited = reversals
      .where((b) => (b.notes ?? '').startsWith('Edited '))
      .length;

  List<NamedAmount> amounts(Map<String, int> map) => [
    for (final e in map.entries)
      if (e.value != 0) NamedAmount(e.key, e.value),
  ]..sort((a, b) => b.paise.compareTo(a.paise));

  final dayKey =
      '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';

  // Watermark across every store table so ANY create/edit/delete invalidates
  // the cached audio summary, while unchanged data replays free from disk.
  final versionParts = <String>[];
  for (final table in const [
    'bills',
    'bill_items',
    'stock_entries',
    'stock_entry_items',
    'stock_movements',
    'khata_entries',
    'expenses',
    'products',
    'customers',
  ]) {
    final row = await db
        .customSelect(
          'SELECT COUNT(*) AS cnt, COALESCE(MAX(updated_at), 0) AS max_u '
          'FROM $table WHERE store_id = ?',
          variables: [Variable.withString(storeId)],
        )
        .getSingle();
    versionParts.add(
      '$table:${row.read<int>('cnt')}:${row.read<int>('max_u')}',
    );
  }

  return DayReport(
    totalSalesPaise: hisaab.totalSalesPaise,
    cashPaise: hisaab.cashPaise,
    upiPaise: hisaab.upiPaise,
    udhaarPaise: hisaab.udhaarPaise,
    billCount: hisaab.billCount,
    cancelledBills: reversals.length - edited,
    editedBills: edited,
    itemsSold: sold.values.where((i) => i.baseQuantity > 0).toList()
      ..sort((a, b) => b.baseQuantity.compareTo(a.baseQuantity)),
    udhaarGiven: amounts(given),
    paymentsReceived: amounts(paid),
    stockPurchases: amounts(purchases),
    stockAdded: [
      for (final e in added.entries)
        if (e.value != 0 && productById[e.key] != null)
          ItemTotal(
            productById[e.key]!.name,
            e.value,
            MeasureUnit.fromKey(productById[e.key]!.unitKey),
          ),
    ],
    expenses: [for (final e in expenses) NamedAmount(e.title, e.amountPaise)],
    newProducts: [
      for (final p in products)
        if (p.deletedAt == null && today(p.createdAt)) p.name,
    ],
    newCustomers: [
      for (final c in customers)
        if (c.deletedAt == null && today(c.createdAt)) c.name,
    ],
    lowStock: [for (final p in hisaab.lowStockProducts) p.name],
    profitPaise: hisaab.estimatedProfitPaise,
    profitIsEstimate: hisaab.isProfitEstimate,
    storeId: storeId,
    dayKey: dayKey,
    dataVersion: versionParts.join('|'),
  );
}
