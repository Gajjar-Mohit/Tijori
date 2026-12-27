/// Period analytics, rankings, and multi-store rollups computed purely in Dart
/// from integer paise and base units. The AI only picks which report to run.
library;

import '../money/money.dart';
import '../units/units.dart';

enum ReportMetric {
  overview,
  sales,
  profit,
  expenses,
  topItems,
  topExpenses,
  topUdhaar,
  storeBreakdown,
  comparePrevious,
}

enum ReportPreset {
  today,
  yesterday,
  thisWeek,
  lastWeek,
  thisMonth,
  lastMonth,
  last7Days,
  last30Days,
  custom,
}

class ReportDateRange {
  const ReportDateRange({
    required this.start,
    required this.endExclusive,
    required this.label,
  });

  /// Local calendar day at 00:00:00 (inclusive).
  final DateTime start;

  /// Local calendar day at 00:00:00 (exclusive).
  final DateTime endExclusive;
  final String label;

  int get dayCount => endExclusive.difference(start).inDays;

  ReportDateRange previousPeriod() {
    final days = dayCount <= 0 ? 1 : dayCount;
    return ReportDateRange(
      start: DateTime(start.year, start.month, start.day - days),
      endExclusive: start,
      label: 'previous $days day${days == 1 ? '' : 's'}',
    );
  }
}

/// Resolves a [ReportPreset] (or explicit custom YYYY-MM-DD bounds) into local
/// calendar dates anchored at [now].
ReportDateRange resolveReportRange({
  required ReportPreset preset,
  DateTime? now,
  DateTime? customStart,
  DateTime? customEnd,
}) {
  final local = (now ?? DateTime.now()).toLocal();
  final todayStart = DateTime(local.year, local.month, local.day);
  final tomorrowStart = DateTime(local.year, local.month, local.day + 1);

  switch (preset) {
    case ReportPreset.today:
      return ReportDateRange(
        start: todayStart,
        endExclusive: tomorrowStart,
        label: 'Today',
      );
    case ReportPreset.yesterday:
      return ReportDateRange(
        start: DateTime(local.year, local.month, local.day - 1),
        endExclusive: todayStart,
        label: 'Yesterday',
      );
    case ReportPreset.thisWeek:
      final monday = todayStart.subtract(Duration(days: local.weekday - 1));
      return ReportDateRange(
        start: monday,
        endExclusive: tomorrowStart,
        label: 'This week',
      );
    case ReportPreset.lastWeek:
      final thisMonday = todayStart.subtract(Duration(days: local.weekday - 1));
      final lastMonday = thisMonday.subtract(const Duration(days: 7));
      return ReportDateRange(
        start: lastMonday,
        endExclusive: thisMonday,
        label: 'Last week',
      );
    case ReportPreset.thisMonth:
      return ReportDateRange(
        start: DateTime(local.year, local.month, 1),
        endExclusive: tomorrowStart,
        label: 'This month',
      );
    case ReportPreset.lastMonth:
      return ReportDateRange(
        start: DateTime(local.year, local.month - 1, 1),
        endExclusive: DateTime(local.year, local.month, 1),
        label: 'Last month',
      );
    case ReportPreset.last7Days:
      return ReportDateRange(
        start: DateTime(local.year, local.month, local.day - 6),
        endExclusive: tomorrowStart,
        label: 'Last 7 days',
      );
    case ReportPreset.last30Days:
      return ReportDateRange(
        start: DateTime(local.year, local.month, local.day - 29),
        endExclusive: tomorrowStart,
        label: 'Last 30 days',
      );
    case ReportPreset.custom:
      final rawStart = customStart ?? todayStart;
      final rawEnd = customEnd ?? rawStart;
      final s = DateTime(rawStart.year, rawStart.month, rawStart.day);
      final e = DateTime(rawEnd.year, rawEnd.month, rawEnd.day);
      final first = s.isAfter(e) ? e : s;
      final last = s.isAfter(e) ? s : e;
      return ReportDateRange(
        start: first,
        endExclusive: DateTime(last.year, last.month, last.day + 1),
        label: _formatShortRange(first, last),
      );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatDay(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String _formatShortRange(DateTime first, DateTime last) {
  if (first.year == last.year &&
      first.month == last.month &&
      first.day == last.day) {
    return _formatDay(first);
  }
  return '${_formatDay(first)} – ${_formatDay(last)}';
}

class TopItemRow {
  const TopItemRow({
    required this.name,
    required this.unit,
    required this.baseQuantity,
    required this.revenuePaise,
    required this.billCount,
  });

  final String name;
  final MeasureUnit unit;
  final int baseQuantity;
  final int revenuePaise;
  final int billCount;
}

class NamedValueRow {
  const NamedValueRow({required this.name, required this.paise});
  final String name;
  final int paise;
}

class StorePeriodRow {
  const StorePeriodRow({
    required this.storeId,
    required this.storeName,
    required this.salesPaise,
    required this.billCount,
    required this.expensesPaise,
    required this.profitPaise,
    required this.profitIsEstimate,
    required this.duePaise,
  });

  final String storeId;
  final String storeName;
  final int salesPaise;
  final int billCount;
  final int expensesPaise;
  final int profitPaise;
  final bool profitIsEstimate;
  final int duePaise;
}

class DayTrendBucket {
  const DayTrendBucket({
    required this.day,
    required this.salesPaise,
    required this.billCount,
  });

  final DateTime day;
  final int salesPaise;
  final int billCount;
}

class PeriodReport {
  const PeriodReport({
    required this.range,
    required this.scopeLabel,
    required this.allStores,
    required this.billCount,
    required this.cancelledBills,
    required this.totalSalesPaise,
    required this.cashPaise,
    required this.upiPaise,
    required this.udhaarPaise,
    required this.expensesPaise,
    required this.profitPaise,
    required this.profitIsEstimate,
    required this.udhaarGivenPaise,
    required this.paymentsReceivedPaise,
    required this.prevSalesPaise,
    required this.prevBillCount,
    required this.prevExpensesPaise,
    required this.topItems,
    required this.topExpenses,
    required this.topUdhaar,
    required this.byStore,
    required this.dailyTrend,
  });

  final ReportDateRange range;
  final String scopeLabel;
  final bool allStores;
  final int billCount;
  final int cancelledBills;
  final int totalSalesPaise;
  final int cashPaise;
  final int upiPaise;
  final int udhaarPaise;
  final int expensesPaise;
  final int profitPaise;
  final bool profitIsEstimate;
  final int udhaarGivenPaise;
  final int paymentsReceivedPaise;
  final int prevSalesPaise;
  final int prevBillCount;
  final int prevExpensesPaise;
  final List<TopItemRow> topItems;
  final List<NamedValueRow> topExpenses;
  final List<NamedValueRow> topUdhaar;
  final List<StorePeriodRow> byStore;
  final List<DayTrendBucket> dailyTrend;

  /// Integer-rounded delta percentage vs previous period, or null if previous
  /// period had zero sales.
  int? get salesChangePercent {
    if (prevSalesPaise <= 0) return null;
    final diff = totalSalesPaise - prevSalesPaise;
    return roundHalfUpDiv(diff * 100, prevSalesPaise);
  }

  DayTrendBucket? get bestDay {
    if (dailyTrend.isEmpty) return null;
    var best = dailyTrend.first;
    for (final b in dailyTrend) {
      if (b.salesPaise > best.salesPaise) best = b;
    }
    return best.salesPaise > 0 ? best : null;
  }
}

/// Formats a crisp, exact spoken/on-screen answer for a [PeriodReport].
String formatPeriodAnswer(
  PeriodReport report,
  ReportMetric metric, {
  bool sortByQuantity = false,
  int limit = 5,
}) {
  final capped = limit.clamp(1, 10);
  final deltaText = _formatDelta(report);
  final header = '${report.range.label} · ${report.scopeLabel}';

  switch (metric) {
    case ReportMetric.topItems:
      final sorted = [...report.topItems]
        ..sort(
          (a, b) => sortByQuantity
              ? b.baseQuantity.compareTo(a.baseQuantity)
              : b.revenuePaise.compareTo(a.revenuePaise),
        );
      if (sorted.isEmpty) return '$header\nNo items sold in this period.';
      final lines = [
        for (var i = 0; i < sorted.length && i < capped; i++)
          '${i + 1}. ${sorted[i].name}: '
              '${formatInr(sorted[i].revenuePaise)} '
              '(${formatQuantity(sorted[i].baseQuantity, sorted[i].unit)})',
      ];
      return '$header\nTop sellers:\n${lines.join('\n')}';

    case ReportMetric.topExpenses:
    case ReportMetric.expenses:
      if (report.expensesPaise <= 0) {
        return '$header\nNo expenses recorded.';
      }
      final lines = [
        for (var i = 0; i < report.topExpenses.length && i < capped; i++)
          '${i + 1}. ${report.topExpenses[i].name}: '
              '${formatInr(report.topExpenses[i].paise)}',
      ];
      return '$header\nExpenses: ${formatInr(report.expensesPaise)}'
          '${lines.isEmpty ? '' : '\n${lines.join('\n')}'}';

    case ReportMetric.topUdhaar:
      if (report.topUdhaar.isEmpty) {
        return '${report.scopeLabel}\nNo udhaar is pending.';
      }
      final totalDue = report.topUdhaar.fold(0, (s, e) => s + e.paise);
      final lines = [
        for (var i = 0; i < report.topUdhaar.length && i < capped; i++)
          '${i + 1}. ${report.topUdhaar[i].name}: '
              '${formatInr(report.topUdhaar[i].paise)}',
      ];
      return '${report.scopeLabel}\nTotal due: ${formatInr(totalDue)}\n'
          '${lines.join('\n')}';

    case ReportMetric.storeBreakdown:
      if (report.byStore.isEmpty) return '$header\nNo stores found.';
      final lines = [
        for (var i = 0; i < report.byStore.length && i < capped; i++)
          '${i + 1}. ${report.byStore[i].storeName}: '
              '${formatInr(report.byStore[i].salesPaise)} '
              '(${report.byStore[i].billCount} '
              'bill${report.byStore[i].billCount == 1 ? '' : 's'})',
      ];
      return '$header\nTotal sales: ${formatInr(report.totalSalesPaise)} '
          '(${report.billCount} bill${report.billCount == 1 ? '' : 's'})'
          '\n${lines.join('\n')}';

    case ReportMetric.profit:
      final est = report.profitIsEstimate
          ? ' (estimate — some cost prices missing)'
          : '';
      return '$header\nProfit: ${formatInr(report.profitPaise)}$est\n'
          'Sales ${formatInr(report.totalSalesPaise)} · '
          'Expenses ${formatInr(report.expensesPaise)}';

    case ReportMetric.sales:
    case ReportMetric.comparePrevious:
      final best = report.bestDay;
      final bestLine = best != null && report.range.dayCount > 1
          ? '\nBest day: ${_formatDay(best.day)} '
                '(${formatInr(best.salesPaise)})'
          : '';
      return '$header\nSales: ${formatInr(report.totalSalesPaise)} '
          'in ${report.billCount} bill${report.billCount == 1 ? '' : 's'}'
          '$deltaText\n'
          'Cash ${formatInr(report.cashPaise)} · '
          'UPI ${formatInr(report.upiPaise)} · '
          'Udhaar ${formatInr(report.udhaarPaise)}'
          '$bestLine';

    case ReportMetric.overview:
      final est = report.profitIsEstimate ? ' (est.)' : '';
      final best = report.bestDay;
      final bestLine = best != null && report.range.dayCount > 1
          ? '\nBest day: ${_formatDay(best.day)} '
                '(${formatInr(best.salesPaise)})'
          : '';
      final cancelLine = report.cancelledBills > 0
          ? ' · ${report.cancelledBills} cancelled'
          : '';
      return '$header\nSales: ${formatInr(report.totalSalesPaise)} '
          '(${report.billCount} bill${report.billCount == 1 ? '' : 's'})'
          '$deltaText$cancelLine\n'
          'Cash ${formatInr(report.cashPaise)} · '
          'UPI ${formatInr(report.upiPaise)} · '
          'Udhaar ${formatInr(report.udhaarPaise)}\n'
          'Expenses ${formatInr(report.expensesPaise)} · '
          'Profit$est ${formatInr(report.profitPaise)}'
          '$bestLine';
  }
}

String _formatDelta(PeriodReport report) {
  if (report.range.dayCount <= 0) return '';
  final pct = report.salesChangePercent;
  if (pct == null) {
    if (report.prevSalesPaise == 0 && report.totalSalesPaise > 0) {
      return ' (up from ₹0)';
    }
    return '';
  }
  if (pct == 0) return ' (same as previous)';
  final sign = pct > 0 ? '+' : '';
  return ' ($sign$pct% vs prev)';
}
