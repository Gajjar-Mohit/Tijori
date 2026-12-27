import 'package:uuid/uuid.dart';

import '../../../core/money/money.dart';
import '../../../core/units/units.dart';

/// A change heard by voice that waits for the shopkeeper's tap.
sealed class PendingAction {
  PendingAction() : id = const Uuid().v4();

  /// Also the idempotency key, so a double tap cannot save twice.
  final String id;

  String get title;
  String get detail;
}

final class PendingKhata extends PendingAction {
  PendingKhata({
    required this.customerName,
    required this.amountPaise,
    required this.isPayment,
    this.customerId,
    this.balancePaise = 0,
  });

  /// Null for a customer who does not exist yet.
  final String? customerId;
  final String customerName;
  final int amountPaise;
  final int balancePaise;
  final bool isPayment;

  @override
  String get title =>
      '${isPayment ? 'Payment from' : 'Udhaar to'} $customerName: '
      '${formatInr(amountPaise)}';

  @override
  String get detail {
    if (customerId == null) return 'New customer';
    final after = balancePaise + (isPayment ? -amountPaise : amountPaise);
    return 'Due ${formatInr(balancePaise)} → ${formatInr(after)}';
  }
}

final class PendingExpense extends PendingAction {
  PendingExpense({required this.name, required this.amountPaise});

  final String name;
  final int amountPaise;

  @override
  String get title => 'Expense: $name ${formatInr(amountPaise)}';

  @override
  String get detail => 'Added to today';
}

class PendingStockLine {
  const PendingStockLine({
    required this.name,
    required this.unit,
    required this.baseQuantity,
    this.productId,
    this.unitCostPaise,
  });

  /// Null creates a new product whose selling price is set later.
  final String? productId;
  final String name;
  final MeasureUnit unit;
  final int baseQuantity;
  final int? unitCostPaise;

  String get label {
    final cost = unitCostPaise == null
        ? ''
        : ' @ ${formatInr(unitCostPaise!)}/${unit.rateLabel}';
    final isNew = productId == null ? ' (new item)' : '';
    return '$name ${formatQuantity(baseQuantity, unit)}$cost$isNew';
  }
}

final class PendingStock extends PendingAction {
  PendingStock({required this.lines, this.supplierName = ''});

  final List<PendingStockLine> lines;
  final String supplierName;

  @override
  String get title =>
      'Add stock${supplierName.isEmpty ? '' : ' from $supplierName'}';

  @override
  String get detail => lines.map((l) => l.label).join('\n');
}
