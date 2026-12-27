import '../../core/hisaab/period_report.dart';
import '../../core/units/units.dart';
import '../database/app_database.dart';
import 'shop_repository.dart';

/// Computes a [PeriodReport] strictly from local SQLite rows (integer paise and
/// integer base units). Supports one store or all active stores combined.
Future<PeriodReport> loadPeriodReport(
  AppDatabase db,
  ShopRepository repo, {
  required ReportDateRange range,
  String? storeId,
  bool allStores = false,
}) async {
  final stores = await repo.getStores();
  final List<Store> targetStores;
  if (allStores || stores.length == 1 && storeId == null) {
    targetStores = stores;
  } else {
    final activeId =
        storeId ??
        (await repo.getSettings())?.activeStoreId ??
        stores.firstOrNull?.id;
    targetStores = stores.where((s) => s.id == activeId).toList();
  }

  final scopeLabel = allStores && targetStores.length > 1
      ? 'All stores (${targetStores.length})'
      : (targetStores.firstOrNull?.name ?? 'Shop');

  final prevRange = range.previousPeriod();
  final startUtc = range.start.toUtc();
  final endUtc = range.endExclusive.toUtc();
  final prevStartUtc = prevRange.start.toUtc();
  final prevEndUtc = prevRange.endExclusive.toUtc();

  bool inRange(DateTime t, DateTime s, DateTime e) =>
      !t.isBefore(s) && t.isBefore(e);

  var billCount = 0;
  var cancelledBills = 0;
  var totalSales = 0;
  var cash = 0;
  var upi = 0;
  var udhaar = 0;
  var totalExpenses = 0;
  var grossMargin = 0;
  var missingCost = false;
  var udhaarGiven = 0;
  var paymentsReceived = 0;
  var prevSales = 0;
  var prevBillCount = 0;
  var prevExpenses = 0;

  final itemMap = <String, TopItemRow>{};
  final expenseMap = <String, int>{};
  final dueMap = <String, int>{};
  final storeRows = <StorePeriodRow>[];
  final dayMap = <DateTime, ({int sales, int bills})>{};

  for (
    var d = range.start;
    d.isBefore(range.endExclusive);
    d = DateTime(d.year, d.month, d.day + 1)
  ) {
    dayMap[d] = (sales: 0, bills: 0);
  }

  for (final store in targetStores) {
    final allBills =
        await (db.select(db.bills)
              ..where((t) => t.storeId.equals(store.id))
              ..where((t) => t.deletedAt.isNull()))
            .get();
    final billById = {for (final b in allBills) b.id: b};
    final reversedIds = {
      for (final b in allBills)
        if (b.reversesBillId != null) b.reversesBillId!,
    };

    var sSales = 0;
    var sBills = 0;
    var sExpenses = 0;
    var sGross = 0;
    var sMissingCost = false;

    for (final bill in allBills) {
      final isCurrent = inRange(bill.createdAt, startUtc, endUtc);
      final isPrev = inRange(bill.createdAt, prevStartUtc, prevEndUtc);
      if (!isCurrent && !isPrev) continue;

      // Never let a reversal of an older-period bill subtract into this window.
      if (bill.status == 'reversal') {
        final orig = billById[bill.reversesBillId];
        if (orig == null) continue;
        final origInSameWindow = isCurrent
            ? inRange(orig.createdAt, startUtc, endUtc)
            : inRange(orig.createdAt, prevStartUtc, prevEndUtc);
        if (!origInSameWindow) continue;
      }

      if (isPrev) {
        if (bill.status == 'completed' && !reversedIds.contains(bill.id)) {
          prevBillCount++;
        }
        prevSales += bill.totalPaise;
        continue;
      }

      if (bill.status == 'completed' && !reversedIds.contains(bill.id)) {
        billCount++;
        sBills++;
        final lt = bill.createdAt.toLocal();
        final dayKey = DateTime(lt.year, lt.month, lt.day);
        final prev = dayMap[dayKey] ?? (sales: 0, bills: 0);
        dayMap[dayKey] = (sales: prev.sales, bills: prev.bills + 1);
      } else if (bill.status == 'reversal' &&
          !(bill.notes ?? '').startsWith('Edited ')) {
        cancelledBills++;
      }

      totalSales += bill.totalPaise;
      sSales += bill.totalPaise;
      switch (bill.paymentMode) {
        case 'cash':
          cash += bill.totalPaise;
        case 'upi':
          upi += bill.totalPaise;
        case 'udhaar':
          udhaar += bill.totalPaise;
      }

      final lt = bill.createdAt.toLocal();
      final dayKey = DateTime(lt.year, lt.month, lt.day);
      final prevBucket = dayMap[dayKey] ?? (sales: 0, bills: 0);
      dayMap[dayKey] = (
        sales: prevBucket.sales + bill.totalPaise,
        bills: prevBucket.bills,
      );

      final items = await (db.select(
        db.billItems,
      )..where((t) => t.billId.equals(bill.id))).get();
      for (final item in items) {
        final unit = MeasureUnit.fromKey(item.unitKey);
        final key = '${item.productNameSnapshot.toLowerCase()}|${item.unitKey}';
        final existing = itemMap[key];
        itemMap[key] = TopItemRow(
          name: existing?.name ?? item.productNameSnapshot,
          unit: unit,
          baseQuantity: (existing?.baseQuantity ?? 0) + item.baseQuantity,
          revenuePaise: (existing?.revenuePaise ?? 0) + item.lineTotalPaise,
          billCount:
              (existing?.billCount ?? 0) + (bill.status == 'completed' ? 1 : 0),
        );
        final cost = item.costPricePaiseSnapshot;
        if (cost == null) {
          missingCost = true;
          sMissingCost = true;
        } else {
          final costTotal = calculateLinePaise(
            baseQuantity: item.baseQuantity,
            ratePaise: cost,
            unit: unit,
          );
          final margin = item.lineTotalPaise - costTotal;
          grossMargin += margin;
          sGross += margin;
        }
      }
    }

    final storeExpenses =
        await (db.select(db.expenses)
              ..where((t) => t.storeId.equals(store.id))
              ..where((t) => t.deletedAt.isNull()))
            .get();
    for (final exp in storeExpenses) {
      if (inRange(exp.createdAt, prevStartUtc, prevEndUtc)) {
        prevExpenses += exp.amountPaise;
      }
      if (inRange(exp.createdAt, startUtc, endUtc)) {
        totalExpenses += exp.amountPaise;
        sExpenses += exp.amountPaise;
        expenseMap[exp.title] = (expenseMap[exp.title] ?? 0) + exp.amountPaise;
      }
    }

    final khata =
        await (db.select(db.khataEntries)
              ..where((t) => t.storeId.equals(store.id))
              ..where((t) => t.deletedAt.isNull()))
            .get();
    for (final k in khata) {
      if (!inRange(k.createdAt, startUtc, endUtc)) continue;
      if (k.entryType == 'payment') {
        paymentsReceived -= k.amountDeltaPaise;
      } else {
        udhaarGiven += k.amountDeltaPaise;
      }
    }

    final customers =
        await (db.select(db.customers)
              ..where((t) => t.storeId.equals(store.id))
              ..where((t) => t.deletedAt.isNull()))
            .get();
    var sDue = 0;
    for (final c in customers) {
      if (c.balanceDuePaise <= 0) continue;
      sDue += c.balanceDuePaise;
      final label = allStores && targetStores.length > 1
          ? '${c.name} (${store.name})'
          : c.name;
      dueMap[label] = (dueMap[label] ?? 0) + c.balanceDuePaise;
    }

    storeRows.add(
      StorePeriodRow(
        storeId: store.id,
        storeName: store.name,
        salesPaise: sSales,
        billCount: sBills,
        expensesPaise: sExpenses,
        profitPaise: sGross - sExpenses,
        profitIsEstimate: sMissingCost,
        duePaise: sDue,
      ),
    );
  }

  final topItems =
      itemMap.values
          .where((i) => i.revenuePaise > 0 && i.baseQuantity > 0)
          .toList()
        ..sort((a, b) => b.revenuePaise.compareTo(a.revenuePaise));
  final topExpenses = [
    for (final e in expenseMap.entries)
      if (e.value > 0) NamedValueRow(name: e.key, paise: e.value),
  ]..sort((a, b) => b.paise.compareTo(a.paise));
  final topUdhaar = [
    for (final e in dueMap.entries)
      if (e.value > 0) NamedValueRow(name: e.key, paise: e.value),
  ]..sort((a, b) => b.paise.compareTo(a.paise));
  storeRows.sort((a, b) => b.salesPaise.compareTo(a.salesPaise));

  final dailyTrend = [
    for (final entry in dayMap.entries)
      DayTrendBucket(
        day: entry.key,
        salesPaise: entry.value.sales,
        billCount: entry.value.bills,
      ),
  ]..sort((a, b) => a.day.compareTo(b.day));

  return PeriodReport(
    range: range,
    scopeLabel: scopeLabel,
    allStores: allStores && targetStores.length > 1,
    billCount: billCount,
    cancelledBills: cancelledBills,
    totalSalesPaise: totalSales,
    cashPaise: cash,
    upiPaise: upi,
    udhaarPaise: udhaar,
    expensesPaise: totalExpenses,
    profitPaise: grossMargin - totalExpenses,
    profitIsEstimate: missingCost,
    udhaarGivenPaise: udhaarGiven,
    paymentsReceivedPaise: paymentsReceived,
    prevSalesPaise: prevSales,
    prevBillCount: prevBillCount,
    prevExpensesPaise: prevExpenses,
    topItems: topItems,
    topExpenses: topExpenses,
    topUdhaar: topUdhaar,
    byStore: storeRows,
    dailyTrend: dailyTrend,
  );
}
