import '../../l10n/app_localizations.dart';

/// Translates known demo seed data & enum keys using offline ARB strings.
///
/// User-created custom names stay as typed while canonical English stays in DB.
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

  static String customerName(AppLocalizations l10n, String rawName) {
    return switch (rawName.trim().toLowerCase()) {
      'ramesh patel' => l10n.custRameshPatel,
      'meena shah' => l10n.custMeenaShah,
      'iqbal bhai' => l10n.custIqbalBhai,
      _ => rawName,
    };
  }

  static String storeCategory(AppLocalizations l10n, String categoryKey) {
    return switch (categoryKey.trim().toLowerCase()) {
      'kirana' => l10n.storeKirana,
      'stationery' => l10n.storeStationery,
      'general' => l10n.storeGeneral,
      'medical' => l10n.storeMedical,
      _ => categoryKey,
    };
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

  static String scenarioLabel(
    AppLocalizations l10n,
    String scenarioId,
    String fallback,
  ) {
    return switch (scenarioId) {
      'full_bill' => l10n.scenFullBill,
      'unclear_qty' => l10n.scenUnclearQty,
      'unknown_item' => l10n.scenUnknownItem,
      'ask_price_reply' => l10n.scenAskPriceReply,
      'add_udhaar' => l10n.scenAddUdhaar,
      'record_payment' => l10n.scenRecordPayment,
      'record_expense' => l10n.scenRecordExpense,
      'get_report' => l10n.todaysSummary,
      'get_stock' => l10n.scenCheckLowStock,
      'too_noisy' => l10n.testTooNoisy,
      'offline' => l10n.testNoInternet,
      'mic_off' => l10n.testMicDenied,
      _ => fallback,
    };
  }
}
