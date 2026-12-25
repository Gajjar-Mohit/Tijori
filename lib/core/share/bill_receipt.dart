import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/database/app_database.dart';
import '../money/money.dart';
import '../units/units.dart';

/// Builds a WhatsApp-friendly receipt text and PDF invoice for sharing/printing.
abstract final class BillReceiptHelper {
  static String buildWhatsAppText({
    required String shopName,
    required Bill bill,
    required List<BillItem> items,
  }) {
    final buf = StringBuffer()
      ..writeln('*$shopName*')
      ..writeln('Bill ${bill.billNumber}')
      ..writeln('-------------------------');
    for (final item in items) {
      final unit = MeasureUnit.fromKey(item.unitKey);
      final qtyRate = formatQuantityByRate(
        baseQuantity: item.baseQuantity,
        ratePaise: item.unitPricePaiseSnapshot,
        unit: unit,
      );
      buf.writeln(
        '${item.productNameSnapshot} ($qtyRate): ${formatInr(item.lineTotalPaise)}',
      );
    }
    buf
      ..writeln('-------------------------')
      ..writeln('*Total: ${formatInr(bill.totalPaise)}*');
    if (bill.paymentMode == 'cash' && bill.cashReceivedPaise > 0) {
      buf.writeln(
        'Cash: ${formatInr(bill.cashReceivedPaise)} · Change: ${formatInr(bill.changePaise)}',
      );
    } else {
      buf.writeln('Payment: ${bill.paymentMode.toUpperCase()}');
    }
    buf.writeln('Thank you! — Powered by Tijori');
    return buf.toString();
  }

  static Future<void> shareBill({
    required String shopName,
    required Bill bill,
    required List<BillItem> items,
  }) async {
    final text = buildWhatsAppText(
      shopName: shopName,
      bill: bill,
      items: items,
    );
    await SharePlus.instance.share(
      ShareParams(text: text, subject: '$shopName — Bill ${bill.billNumber}'),
    );
  }

  static Future<void> shareReminder({
    required String shopName,
    required Customer customer,
  }) async {
    final text =
        'Namaste ${customer.name}, friendly reminder from $shopName: your khata balance due is ${formatInr(customer.balanceDuePaise)}. Thank you!';
    await SharePlus.instance.share(
      ShareParams(text: text, subject: '$shopName — Khata Reminder'),
    );
  }

  static Future<void> shareOrderList({
    required String shopName,
    required List<Product> lowStockItems,
  }) async {
    final buf = StringBuffer()
      ..writeln('*$shopName — Order List*')
      ..writeln('-------------------------');
    for (final p in lowStockItems) {
      final unit = MeasureUnit.fromKey(p.unitKey);
      buf.writeln(
        '- ${p.name} (left: ${formatQuantity(p.stockBaseQty, unit)})',
      );
    }
    await SharePlus.instance.share(
      ShareParams(text: buf.toString(), subject: '$shopName — Order List'),
    );
  }

  static Future<Uint8List> buildPdfBytes({
    required String shopName,
    required Bill bill,
    required List<BillItem> items,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(14),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              shopName,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Bill ${bill.billNumber} | ${bill.paymentMode.toUpperCase()}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.Divider(),
            for (final item in items)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${item.productNameSnapshot} (${formatQuantity(item.baseQuantity, MeasureUnit.fromKey(item.unitKey))})',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                    pw.Text(
                      _pdfInr(item.lineTotalPaise),
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  _pdfInr(bill.totalPaise),
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (bill.paymentMode == 'cash' && bill.cashReceivedPaise > 0) ...[
              pw.SizedBox(height: 4),
              pw.Text(
                'Cash: ${_pdfInr(bill.cashReceivedPaise)}  |  Change: ${_pdfInr(bill.changePaise)}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
            pw.SizedBox(height: 8),
            pw.Text(
              'Thank you! - Tijori',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  static String _pdfInr(int paise) => formatInr(paise).replaceAll('₹', 'Rs. ');

  static Future<void> printBill({
    required String shopName,
    required Bill bill,
    required List<BillItem> items,
  }) async {
    await Printing.layoutPdf(
      name: '${shopName}_${bill.billNumber}.pdf',
      onLayout: (_) =>
          buildPdfBytes(shopName: shopName, bill: bill, items: items),
    );
  }
}
