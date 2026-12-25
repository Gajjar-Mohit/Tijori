import 'voice_command.dart';

/// Draft stock rows returned by [BillPhotoReader.readSupplierBill].
class SupplierBillDraft {
  const SupplierBillDraft({
    required this.supplierName,
    required this.billRef,
    required this.rows,
    required this.isDemo,
  });

  final String supplierName;
  final String billRef;
  final List<ParsedStockRow> rows;
  final bool isDemo;
}

/// OCR / vision seam that turns a supplier bill photo into draft stock rows.
///
/// Part 2 plugs in Sarvam OCR / Vision behind this interface.
abstract interface class BillPhotoReader {
  bool get isDemo;

  Future<SupplierBillDraft> readSupplierBill({String? imagePath});
}
