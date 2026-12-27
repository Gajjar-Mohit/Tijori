import '../../../core/voice/shop_agent.dart';
import '../../../data/database/app_database.dart';

/// "Which Suresh?": a spoken name that fits more than one customer.
class CustomerChoice {
  const CustomerChoice({
    required this.spokenName,
    required this.matches,
    this.khata,
    this.forBill = false,
  });

  final String spokenName;
  final List<Customer> matches;

  /// The udhaar or payment waiting for this answer, if any.
  final KhataChange? khata;

  /// True when the answer is the customer of the current bill.
  final bool forBill;

  /// A new customer may be added only if nobody has exactly this name.
  bool get canAddNew =>
      khata != null &&
      !matches.any((c) => c.name.toLowerCase() == spokenName.toLowerCase());
}
