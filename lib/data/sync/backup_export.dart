import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/app_database.dart';

/// Exports local Drift data as JSON or CSV for user-owned offline backup.
abstract final class BackupExporter {
  static Future<String> buildJsonBackup(AppDatabase db) async {
    final stores = await db.select(db.stores).get();
    final products = await db.select(db.products).get();
    final customers = await db.select(db.customers).get();
    final bills = await db.select(db.bills).get();
    final billItems = await db.select(db.billItems).get();
    final stockEntries = await db.select(db.stockEntries).get();
    final stockEntryItems = await db.select(db.stockEntryItems).get();
    final stockMovements = await db.select(db.stockMovements).get();
    final expenses = await db.select(db.expenses).get();
    final khataEntries = await db.select(db.khataEntries).get();

    final map = {
      'schema_version': db.schemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'stores': stores.map((r) => r.toJson()).toList(),
      'products': products.map((r) => r.toJson()).toList(),
      'customers': customers.map((r) => r.toJson()).toList(),
      'bills': bills.map((r) => r.toJson()).toList(),
      'bill_items': billItems.map((r) => r.toJson()).toList(),
      'stock_entries': stockEntries.map((r) => r.toJson()).toList(),
      'stock_entry_items': stockEntryItems.map((r) => r.toJson()).toList(),
      'stock_movements': stockMovements.map((r) => r.toJson()).toList(),
      'expenses': expenses.map((r) => r.toJson()).toList(),
      'khata_entries': khataEntries.map((r) => r.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  static Future<String> buildBillsCsv(AppDatabase db) async {
    final buf = StringBuffer()
      ..writeln(
        'bill_number,status,payment_mode,total_rupees,cash_received_rupees,change_rupees,created_at_utc,notes',
      );
    final bills = await db.select(db.bills).get();
    for (final b in bills) {
      String esc(String? v) => '"${(v ?? '').replaceAll('"', '""')}"';
      buf.writeln(
        [
          esc(b.billNumber),
          esc(b.status),
          esc(b.paymentMode),
          (b.totalPaise / 100).toStringAsFixed(2),
          (b.cashReceivedPaise / 100).toStringAsFixed(2),
          (b.changePaise / 100).toStringAsFixed(2),
          esc(b.createdAt.toUtc().toIso8601String()),
          esc(b.notes),
        ].join(','),
      );
    }
    return buf.toString();
  }

  static Future<void> shareJsonBackup(AppDatabase db) async {
    final jsonText = await buildJsonBackup(db);
    await _shareTempFile(
      fileName: 'tijori-backup-${_stamp()}.json',
      content: jsonText,
      subject: 'Tijori Backup (JSON)',
    );
  }

  static Future<void> shareBillsCsv(AppDatabase db) async {
    final csvText = await buildBillsCsv(db);
    await _shareTempFile(
      fileName: 'tijori-bills-${_stamp()}.csv',
      content: csvText,
      subject: 'Tijori Bills Export (CSV)',
    );
  }

  static String _stamp() {
    final now = DateTime.now().toUtc();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  }

  static Future<void> _shareTempFile({
    required String fileName,
    required String content,
    required String subject,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(content);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], subject: subject),
    );
  }
}
