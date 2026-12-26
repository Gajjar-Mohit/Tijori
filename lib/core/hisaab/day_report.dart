/// Everything that happened in one business day, and the script read aloud.
///
/// The script is built from fixed sentence templates, so it costs no LLM
/// tokens and cannot contain an invented number.
library;

import '../money/money.dart';
import '../units/units.dart';

class ItemTotal {
  const ItemTotal(this.name, this.baseQuantity, this.unit);
  final String name;
  final int baseQuantity;
  final MeasureUnit unit;
}

class NamedAmount {
  const NamedAmount(this.name, this.paise);
  final String name;
  final int paise;
}

class DayReport {
  const DayReport({
    required this.totalSalesPaise,
    required this.cashPaise,
    required this.upiPaise,
    required this.udhaarPaise,
    required this.billCount,
    required this.cancelledBills,
    required this.editedBills,
    required this.itemsSold,
    required this.udhaarGiven,
    required this.paymentsReceived,
    required this.stockPurchases,
    required this.stockAdded,
    required this.expenses,
    required this.newProducts,
    required this.newCustomers,
    required this.lowStock,
    required this.profitPaise,
    required this.profitIsEstimate,
  });

  final int totalSalesPaise;
  final int cashPaise;
  final int upiPaise;
  final int udhaarPaise;
  final int billCount;
  final int cancelledBills;
  final int editedBills;
  final List<ItemTotal> itemsSold;
  final List<NamedAmount> udhaarGiven;
  final List<NamedAmount> paymentsReceived;

  /// Priced stock entries, per supplier.
  final List<NamedAmount> stockPurchases;

  /// Net quantity received or manually adjusted, per product.
  final List<ItemTotal> stockAdded;
  final List<NamedAmount> expenses;
  final List<String> newProducts;
  final List<String> newCustomers;
  final List<String> lowStock;
  final int profitPaise;
  final bool profitIsEstimate;
}

/// Sarvam TTS language code for the script produced for [languageCode].
String summaryTtsLanguage(String languageCode) => switch (languageCode) {
  'hi' => 'hi-IN',
  'gu' => 'gu-IN',
  _ => 'en-IN',
};

const Map<String, Map<String, String>> _phrases = {
  'en': {
    'sales': 'Today you sold {a} in {n} bills.',
    'modes': 'Cash {a}, UPI {b}, udhaar {c}.',
    'items': 'Items sold: {list}.',
    'udhaar': 'Udhaar given: {list}.',
    'payments': 'Payments received: {list}.',
    'purchases': 'Stock bought from: {list}.',
    'stock': 'Stock changes: {list}.',
    'expenses': 'Expenses, total {a}: {list}.',
    'cancelled': '{n} bills were cancelled.',
    'edited': '{n} bills were edited.',
    'products': 'New products: {list}.',
    'customers': 'New customers: {list}.',
    'low': 'Running low: {list}.',
    'profit': 'Profit is {a}.',
    'estimate': 'Estimated profit is {a}. Some cost prices are missing.',
    'more': 'and {n} more',
    'quiet': 'Nothing was recorded today.',
  },
  'hi': {
    'sales': 'आज {n} बिल में {a} की बिक्री हुई।',
    'modes': 'नकद {a}, यूपीआई {b}, उधार {c}।',
    'items': 'बिका हुआ सामान: {list}।',
    'udhaar': 'उधार दिया: {list}।',
    'payments': 'पैसे मिले: {list}।',
    'purchases': 'माल खरीदा: {list}।',
    'stock': 'स्टॉक में बदलाव: {list}।',
    'expenses': 'कुल खर्च {a}: {list}।',
    'cancelled': '{n} बिल रद्द हुए।',
    'edited': '{n} बिल बदले गए।',
    'products': 'नया सामान: {list}।',
    'customers': 'नए ग्राहक: {list}।',
    'low': 'स्टॉक कम है: {list}।',
    'profit': 'मुनाफ़ा {a} है।',
    'estimate': 'अंदाज़न मुनाफ़ा {a} है। कुछ खरीद भाव नहीं हैं।',
    'more': 'और {n} अन्य',
    'quiet': 'आज कुछ दर्ज नहीं हुआ।',
  },
  'gu': {
    'sales': 'આજે {n} બિલમાં {a} નું વેચાણ થયું.',
    'modes': 'રોકડા {a}, યુપીઆઈ {b}, ઉધાર {c}.',
    'items': 'વેચાયેલો સામાન: {list}.',
    'udhaar': 'ઉધાર આપ્યું: {list}.',
    'payments': 'પૈસા મળ્યા: {list}.',
    'purchases': 'માલ ખરીદ્યો: {list}.',
    'stock': 'સ્ટોકમાં ફેરફાર: {list}.',
    'expenses': 'કુલ ખર્ચ {a}: {list}.',
    'cancelled': '{n} બિલ રદ થયા.',
    'edited': '{n} બિલ બદલાયા.',
    'products': 'નવો સામાન: {list}.',
    'customers': 'નવા ગ્રાહક: {list}.',
    'low': 'સ્ટોક ઓછો છે: {list}.',
    'profit': 'નફો {a} છે.',
    'estimate': 'અંદાજે નફો {a} છે. અમુક ખરીદ ભાવ બાકી છે.',
    'more': 'અને બીજા {n}',
    'quiet': 'આજે કંઈ નોંધાયું નથી.',
  },
};

/// Long lists name the first [listLimit] entries and count the rest, so no
/// category is dropped while the audio stays short and cheap.
String buildSummaryScript(
  DayReport report,
  String languageCode, {
  int listLimit = 5,
}) {
  final p = _phrases[languageCode] ?? _phrases['en']!;
  String say(String key, [Map<String, String> values = const {}]) {
    var text = p[key]!;
    values.forEach((k, v) => text = text.replaceAll('{$k}', v));
    return text;
  }

  String list<T>(List<T> items, String Function(T) label) {
    final shown = items.take(listLimit).map(label).join(', ');
    final rest = items.length - listLimit;
    return rest > 0 ? '$shown ${say('more', {'n': '$rest'})}' : shown;
  }

  String qty(ItemTotal i) =>
      '${i.name} ${formatQuantity(i.baseQuantity, i.unit)}';
  String money(NamedAmount a) => '${a.name} ${formatInr(a.paise)}';

  final out = <String>[];
  if (report.billCount > 0 || report.totalSalesPaise != 0) {
    out
      ..add(
        say('sales', {
          'a': formatInr(report.totalSalesPaise),
          'n': '${report.billCount}',
        }),
      )
      ..add(
        say('modes', {
          'a': formatInr(report.cashPaise),
          'b': formatInr(report.upiPaise),
          'c': formatInr(report.udhaarPaise),
        }),
      );
  }
  void addList<T>(String key, List<T> items, String Function(T) label) {
    if (items.isNotEmpty) out.add(say(key, {'list': list(items, label)}));
  }

  addList('items', report.itemsSold, qty);
  addList('udhaar', report.udhaarGiven, money);
  addList('payments', report.paymentsReceived, money);
  addList('purchases', report.stockPurchases, money);
  addList('stock', report.stockAdded, qty);
  if (report.expenses.isNotEmpty) {
    final total = report.expenses.fold(0, (s, e) => s + e.paise);
    out.add(
      say('expenses', {
        'a': formatInr(total),
        'list': list(report.expenses, money),
      }),
    );
  }
  if (report.cancelledBills > 0) {
    out.add(say('cancelled', {'n': '${report.cancelledBills}'}));
  }
  if (report.editedBills > 0) {
    out.add(say('edited', {'n': '${report.editedBills}'}));
  }
  addList('products', report.newProducts, (s) => s);
  addList('customers', report.newCustomers, (s) => s);
  final recorded = out.isNotEmpty;
  if (!recorded) out.add(say('quiet'));
  addList('low', report.lowStock, (s) => s);
  if (report.billCount > 0) {
    out.add(
      say(report.profitIsEstimate ? 'estimate' : 'profit', {
        'a': formatInr(report.profitPaise),
      }),
    );
  }
  return out.join(' ');
}

/// Splits [text] into pieces within the TTS request limit, on word breaks.
List<String> chunkForSpeech(String text, {int limit = 2400}) {
  final chunks = <String>[];
  var rest = text.trim();
  while (rest.length > limit) {
    final window = rest.substring(0, limit);
    var cut = 0;
    for (final end in ['. ', '। ', ', ', ' ']) {
      final at = window.lastIndexOf(end);
      if (at > 0) {
        cut = at + end.length;
        break;
      }
    }
    if (cut == 0) cut = limit;
    chunks.add(rest.substring(0, cut).trim());
    rest = rest.substring(cut).trim();
  }
  if (rest.isNotEmpty) chunks.add(rest);
  return chunks;
}
