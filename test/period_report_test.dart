import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/app/app_providers.dart';
import 'package:tijori/core/hisaab/period_report.dart';
import 'package:tijori/core/units/units.dart';
import 'package:tijori/core/voice/fake_voice_services.dart';
import 'package:tijori/core/voice/shop_agent.dart';
import 'package:tijori/core/voice/voice_providers.dart';
import 'package:tijori/data/database/app_database.dart';
import 'package:tijori/data/repositories/period_report_repository.dart';
import 'package:tijori/data/repositories/shop_repository.dart';
import 'package:tijori/data/sarvam/sarvam_shop_agent.dart';
import 'package:tijori/features/voice/application/voice_session_controller.dart';

String _reply(String name, Map<String, Object?> args) => jsonEncode({
  'choices': [
    {
      'message': {
        'tool_calls': [
          {
            'function': {'name': name, 'arguments': jsonEncode(args)},
          },
        ],
      },
    },
  ],
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('date ranges and model parsing', () {
    test('resolves presets and custom reversed ranges cleanly', () {
      // Saturday 26 Dec 2026
      final now = DateTime(2026, 12, 26, 14, 30);
      final week = resolveReportRange(preset: ReportPreset.thisWeek, now: now);
      expect(week.start, DateTime(2026, 12, 21));
      expect(week.endExclusive, DateTime(2026, 12, 27));

      final lastWeek = resolveReportRange(
        preset: ReportPreset.lastWeek,
        now: now,
      );
      expect(lastWeek.start, DateTime(2026, 12, 14));
      expect(lastWeek.endExclusive, DateTime(2026, 12, 21));

      final lastMonth = resolveReportRange(
        preset: ReportPreset.lastMonth,
        now: now,
      );
      expect(lastMonth.start, DateTime(2026, 11, 1));
      expect(lastMonth.endExclusive, DateTime(2026, 12, 1));

      final custom = resolveReportRange(
        preset: ReportPreset.custom,
        now: now,
        customStart: DateTime(2026, 12, 15),
        customEnd: DateTime(2026, 12, 10),
      );
      expect(custom.start, DateTime(2026, 12, 10));
      expect(custom.endExclusive, DateTime(2026, 12, 16));
      expect(custom.dayCount, 6);
    });

    test('parses report_query tool call with dates and flags', () {
      final actions = parseAgentResponse(
        _reply('report_query', {
          'metric': 'top_items',
          'preset': 'custom',
          'start_date': '2026-12-01',
          'end_date': '2026-12-15',
          'all_stores': true,
          'sort_by_quantity': true,
          'limit': 3,
        }),
      )!;
      final q = actions.single as AskReport;
      expect(q.metric, ReportMetric.topItems);
      expect(q.preset, ReportPreset.custom);
      expect(q.customStart, DateTime(2026, 12, 1));
      expect(q.customEnd, DateTime(2026, 12, 15));
      expect(q.allStores, isTrue);
      expect(q.sortByQuantity, isTrue);
      expect(q.limit, 3);
    });
  });

  group('multi-store calculations and voice integration', () {
    late AppDatabase db;
    late ShopRepository repo;
    late Store kirana;
    late Store stationery;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = ShopRepository(db);
      kirana = await repo.createStore(
        name: 'Shree Ganesh Kirana',
        category: 'kirana',
        seedStarterItems: false,
      );
      stationery = await repo.createStore(
        name: 'Ganesh Stationery',
        category: 'stationery',
        seedStarterItems: false,
        activate: false,
      );
    });
    tearDown(() => db.close());

    test(
      'computes rankings, trends, and combined all-store totals accurately',
      () async {
        final dal = await repo.upsertProduct(
          storeId: kirana.id,
          name: 'Toor dal',
          unit: MeasureUnit.weight,
          sellingPricePaise: 14000,
          costPricePaise: 12000,
        );
        final pen = await repo.upsertProduct(
          storeId: stationery.id,
          name: 'Ball pen',
          unit: MeasureUnit.count,
          sellingPricePaise: 1000,
          costPricePaise: 600,
        );

        // Today: Kirana sells 2 kg dal (₹280, margin ₹40), Stationery sells 10 pens (₹100, margin ₹40).
        await repo.saveBill(
          storeId: kirana.id,
          idempotencyKey: 'k-today',
          paymentMode: 'cash',
          items: [
            BillItemInput(
              productId: dal.id,
              productName: dal.name,
              unit: MeasureUnit.weight,
              baseQuantity: 2000,
              unitPricePaise: 14000,
              costPricePaise: 12000,
            ),
          ],
        );
        await repo.saveBill(
          storeId: stationery.id,
          idempotencyKey: 's-today',
          paymentMode: 'upi',
          items: [
            BillItemInput(
              productId: pen.id,
              productName: pen.name,
              unit: MeasureUnit.count,
              baseQuantity: 10,
              unitPricePaise: 1000,
              costPricePaise: 600,
            ),
          ],
        );

        // Previous period bill on Kirana (yesterday): ₹140.
        final prevBill = await repo.saveBill(
          storeId: kirana.id,
          idempotencyKey: 'k-yest',
          paymentMode: 'cash',
          items: [
            BillItemInput(
              productId: dal.id,
              productName: dal.name,
              unit: MeasureUnit.weight,
              baseQuantity: 1000,
              unitPricePaise: 14000,
              costPricePaise: 12000,
            ),
          ],
        );
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        await (db.update(db.bills)..where((t) => t.id.equals(prevBill.bill.id)))
            .write(BillsCompanion(createdAt: Value(yesterday.toUtc())));

        // Reversal of yesterday's bill created TODAY must NOT reduce today's sales.
        await repo.reverseBill(prevBill.bill.id);

        await repo.addExpense(
          storeId: kirana.id,
          title: 'Tempo',
          amountPaise: 2000,
          category: 'Delivery',
        );
        final cust1 = await repo.createCustomer(
          storeId: kirana.id,
          name: 'Ramesh',
        );
        await repo.recordKhataEntry(
          customerId: cust1.id,
          entryType: 'udhaar',
          amountPaise: 50000,
        );
        final cust2 = await repo.createCustomer(
          storeId: stationery.id,
          name: 'Meena',
        );
        await repo.recordKhataEntry(
          customerId: cust2.id,
          entryType: 'udhaar',
          amountPaise: 90000,
        );

        final todayRange = resolveReportRange(preset: ReportPreset.today);
        final single = await loadPeriodReport(
          db,
          repo,
          range: todayRange,
          storeId: kirana.id,
        );
        expect(single.totalSalesPaise, 28000);
        expect(single.expensesPaise, 2000);
        expect(single.profitPaise, 2000);
        expect(single.prevSalesPaise, 14000);
        expect(single.salesChangePercent, 100);
        expect(
          formatPeriodAnswer(single, ReportMetric.overview),
          contains('+100%'),
        );

        final combined = await loadPeriodReport(
          db,
          repo,
          range: todayRange,
          allStores: true,
        );
        expect(combined.allStores, isTrue);
        expect(combined.totalSalesPaise, 38000);
        expect(combined.billCount, 2);
        expect(combined.byStore.first.storeName, 'Shree Ganesh Kirana');
        expect(combined.byStore.last.storeName, 'Ganesh Stationery');
        expect(combined.topUdhaar.first.name, 'Meena (Ganesh Stationery)');
        expect(combined.topUdhaar.first.paise, 90000);
        expect(
          formatPeriodAnswer(combined, ReportMetric.topItems),
          contains('1. Toor dal: ₹280'),
        );
        expect(
          formatPeriodAnswer(combined, ReportMetric.storeBreakdown),
          contains('All stores (2)'),
        );
      },
    );

    test('offline voice phrases trigger Batch 2 period report card', () async {
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          shopRepositoryProvider.overrideWithValue(repo),
          shopAgentProvider.overrideWithValue(null),
          speechToTextProvider.overrideWithValue(FakeSpeechToText()),
        ],
      );
      addTearDown(container.dispose);

      final session = container.read(voiceSessionControllerProvider.notifier);
      await session.handleFinalTranscript('sab dukaano ka is hafte hisaab');
      final st = container.read(voiceSessionControllerProvider);
      expect(st.report, isNotNull);
      expect(st.report!.allStores, isTrue);
      expect(st.report!.range.label, 'This week');
      expect(st.reportMetric, ReportMetric.storeBreakdown);
      expect(st.message, contains('All stores (2)'));
    });
  });
}
