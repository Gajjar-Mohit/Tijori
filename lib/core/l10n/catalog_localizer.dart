import '../../l10n/app_localizations.dart';

/// Translates known demo seed data & enum keys using offline ARB strings.
///
/// User-created custom product/customer/expense names are returned unchanged.
abstract final class CatalogLocalizer {
  static String productName(AppLocalizations l10n, String rawName) {
    return switch (rawName.trim().toLowerCase()) {
      'aata' => l10n.prodAata,
      'toor dal' => l10n.prodToorDal,
      'jeera' => l10n.prodJeera,
      'cheeni' => l10n.prodCheeni,
      'tel' => l10n.prodTel,
      'moong dal' => l10n.prodMoongDal,
      _ => rawName,
    };
  }

  static String shopName(AppLocalizations l10n, String rawName) {
    if (rawName.trim() == 'Shree Ganesh Kirana') {
      return l10n.demoShopName;
    }
    return rawName;
  }

  static String paymentMode(AppLocalizations l10n, String modeKey) {
    return switch (modeKey.toLowerCase()) {
      'cash' => l10n.cash,
      'upi' => l10n.upi,
      'udhaar' => l10n.udhaar,
      _ => modeKey.toUpperCase(),
    };
  }

  static String category(AppLocalizations l10n, String rawCategory) {
    return switch (rawCategory.trim().toLowerCase()) {
      'shop' => l10n.catShop,
      'delivery' => l10n.catDelivery,
      'packaging' => l10n.catPackaging,
      'wages' => l10n.catWages,
      'utility' => l10n.catUtility,
      _ => rawCategory,
    };
  }

  static String expenseTitle(AppLocalizations l10n, String rawTitle) {
    return switch (rawTitle.trim().toLowerCase()) {
      'transport / tempo' => l10n.expTransportTempo,
      'chai & snacks' => l10n.expChaiSnacks,
      'carry bags' => l10n.expCarryBags,
      _ => rawTitle,
    };
  }
}
