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
  'mr' => 'mr-IN',
  'bn' => 'bn-IN',
  'ta' => 'ta-IN',
  'te' => 'te-IN',
  'kn' => 'kn-IN',
  'ml' => 'ml-IN',
  'pa' => 'pa-IN',
  'or' => 'od-IN',
  _ => 'en-IN',
};

const Map<String, Map<String, String>> _phrases = {
  'en': {
    'sales_one': 'Today you sold {a} in 1 bill.',
    'sales': 'Today you sold {a} in {n} bills.',
    'modes': 'Cash {a}, UPI {b}, udhaar {c}.',
    'items': 'Items sold: {list}.',
    'udhaar': 'Udhaar given: {list}.',
    'payments': 'Payments received: {list}.',
    'purchases': 'Stock bought from: {list}.',
    'stock': 'Stock changes: {list}.',
    'expenses': 'Expenses, total {a}: {list}.',
    'cancelled_one': '1 bill was cancelled.',
    'cancelled': '{n} bills were cancelled.',
    'edited_one': '1 bill was edited.',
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
    'sales_one': 'आज 1 बिल में {a} की बिक्री हुई।',
    'sales': 'आज {n} बिल में {a} की बिक्री हुई।',
    'modes': 'नकद {a}, यूपीआई {b}, उधार {c}।',
    'items': 'बिका हुआ सामान: {list}।',
    'udhaar': 'उधार दिया: {list}।',
    'payments': 'पैसे मिले: {list}।',
    'purchases': 'माल खरीदा: {list}।',
    'stock': 'स्टॉक में बदलाव: {list}।',
    'expenses': 'कुल खर्च {a}: {list}।',
    'cancelled_one': '1 बिल रद्द हुआ।',
    'cancelled': '{n} बिल रद्द हुए।',
    'edited_one': '1 बिल बदला गया।',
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
    'sales_one': 'આજે 1 બિલમાં {a} નું વેચાણ થયું.',
    'sales': 'આજે {n} બિલમાં {a} નું વેચાણ થયું.',
    'modes': 'રોકડા {a}, યુપીઆઈ {b}, ઉધાર {c}.',
    'items': 'વેચાયેલો સામાન: {list}.',
    'udhaar': 'ઉધાર આપ્યું: {list}.',
    'payments': 'પૈસા મળ્યા: {list}.',
    'purchases': 'માલ ખરીદ્યો: {list}.',
    'stock': 'સ્ટોકમાં ફેરફાર: {list}.',
    'expenses': 'કુલ ખર્ચ {a}: {list}.',
    'cancelled_one': '1 બિલ રદ થયું.',
    'cancelled': '{n} બિલ રદ થયા.',
    'edited_one': '1 બિલ બદલાયું.',
    'edited': '{n} બિલ બદલાયા.',
    'products': 'નવો સામાન: {list}.',
    'customers': 'નવા ગ્રાહક: {list}.',
    'low': 'સ્ટોક ઓછો છે: {list}.',
    'profit': 'નફો {a} છે.',
    'estimate': 'અંદાજે નફો {a} છે. અમુક ખરીદ ભાવ બાકી છે.',
    'more': 'અને બીજા {n}',
    'quiet': 'આજે કંઈ નોંધાયું નથી.',
  },
  'mr': {
    'sales_one': 'आज 1 बिलात {a} ची विक्री झाली.',
    'sales': 'आज {n} बिलांत {a} ची विक्री झाली.',
    'modes': 'रोख {a}, यूपीआय {b}, उधार {c}.',
    'items': 'विकलेले साहित्य: {list}.',
    'udhaar': 'उधार दिले: {list}.',
    'payments': 'पैसे मिळाले: {list}.',
    'purchases': 'माल खरेदी केला: {list}.',
    'stock': 'स्टॉक बदल: {list}.',
    'expenses': 'एकूण खर्च {a}: {list}.',
    'cancelled_one': '1 बिल रद्द झाले.',
    'cancelled': '{n} बिले रद्द झाली.',
    'edited_one': '1 बिल बदलले.',
    'edited': '{n} बिले बदलली.',
    'products': 'नवीन वस्तू: {list}.',
    'customers': 'नवीन ग्राहक: {list}.',
    'low': 'स्टॉक कमी आहे: {list}.',
    'profit': 'नफा {a} आहे.',
    'estimate': 'अंदाजे नफा {a} आहे. काही खरेदी भाव बाकी आहेत.',
    'more': 'आणि आणखी {n}',
    'quiet': 'आज काहीही नोंदवले गेले नाही.',
  },
  'bn': {
    'sales_one': 'আজ 1টি বিলে {a} বিক্রি হয়েছে।',
    'sales': 'আজ {n}টি বিলে {a} বিক্রি হয়েছে।',
    'modes': 'নগদ {a}, ইউপিআই {b}, বাকি {c}।',
    'items': 'বিক্রিত জিনিস: {list}।',
    'udhaar': 'বাকি দেওয়া: {list}।',
    'payments': 'টাকা পাওয়া গেছে: {list}।',
    'purchases': 'মাল কেনা হয়েছে: {list}।',
    'stock': 'স্টক পরিবর্তন: {list}।',
    'expenses': 'মোট খরচ {a}: {list}।',
    'cancelled_one': '1টি বিল বাতিল হয়েছে।',
    'cancelled': '{n}টি বিল বাতিল হয়েছে।',
    'edited_one': '1টি বিল বদলানো হয়েছে।',
    'edited': '{n}টি বিল বদলানো হয়েছে।',
    'products': 'নতুন পণ্য: {list}।',
    'customers': 'নতুন গ্রাহক: {list}।',
    'low': 'স্টক কম আছে: {list}।',
    'profit': 'লাভ {a}।',
    'estimate': 'আনুমানিক লাভ {a}। কিছু কেনা দাম নেই।',
    'more': 'এবং আরও {n}টি',
    'quiet': 'আজ কিছু নথিভুক্ত হয়নি।',
  },
  'ta': {
    'sales_one': 'இன்று 1 பில்லில் {a} விற்பனை ஆனது.',
    'sales': 'இன்று {n} பில்களில் {a} விற்பனை ஆனது.',
    'modes': 'ரொக்கம் {a}, யூபிஐ {b}, கடன் {c}.',
    'items': 'விற்கப்பட்ட பொருட்கள்: {list}.',
    'udhaar': 'கடன் கொடுத்தது: {list}.',
    'payments': 'பெற்ற தொகை: {list}.',
    'purchases': 'வாங்கிய சரக்கு: {list}.',
    'stock': 'இருப்பு மாற்றங்கள்: {list}.',
    'expenses': 'மொத்த செலவு {a}: {list}.',
    'cancelled_one': '1 பில் ரத்து செய்யப்பட்டது.',
    'cancelled': '{n} பில்கள் ரத்து செய்யப்பட்டன.',
    'edited_one': '1 பில் திருத்தப்பட்டது.',
    'edited': '{n} பில்கள் திருத்தப்பட்டன.',
    'products': 'புதிய பொருட்கள்: {list}.',
    'customers': 'புதிய வாடிக்கையாளர்கள்: {list}.',
    'low': 'குறைந்த இருப்பு: {list}.',
    'profit': 'லாபம் {a}.',
    'estimate': 'மதிப்பிடப்பட்ட லாபம் {a}. சில கொள்முதல் விலைகள் இல்லை.',
    'more': 'மற்றும் {n} கூடுதல்',
    'quiet': 'இன்று எதுவும் பதிவு செய்யப்படவில்லை.',
  },
  'te': {
    'sales_one': 'ఈరోజు 1 బిల్లులో {a} అమ్మకాలు జరిగాయి.',
    'sales': 'ఈరోజు {n} బిల్లులలో {a} అమ్మకాలు జరిగాయి.',
    'modes': 'నగదు {a}, యూపీఐ {b}, అప్పు {c}.',
    'items': 'అమ్మిన వస్తువులు: {list}.',
    'udhaar': 'అప్పు ఇచ్చినవి: {list}.',
    'payments': 'అందిన డబ్బు: {list}.',
    'purchases': 'కొనుగోలు చేసిన స్టాక్: {list}.',
    'stock': 'స్టాక్ మార్పులు: {list}.',
    'expenses': 'మొత్తం ఖర్చులు {a}: {list}.',
    'cancelled_one': '1 బిల్లు రద్దయింది.',
    'cancelled': '{n} బిల్లులు రద్దయ్యాయి.',
    'edited_one': '1 బిల్లు సవరించబడింది.',
    'edited': '{n} బిల్లులు సవరించబడ్డాయి.',
    'products': 'కొత్త వస్తువులు: {list}.',
    'customers': 'కొత్త కస్టమర్లు: {list}.',
    'low': 'స్టాక్ తక్కువగా ఉంది: {list}.',
    'profit': 'లాభం {a}.',
    'estimate': 'అంచనా లాభం {a}. కొన్ని కొనుగోలు ధరలు లేవు.',
    'more': 'మరియు {n} అదనపు',
    'quiet': 'ఈరోజు ఏమీ నమోదు కాలేదు.',
  },
  'kn': {
    'sales_one': 'ಇಂದು 1 ಬಿಲ್‌ನಲ್ಲಿ {a} ಮಾರಾಟವಾಗಿದೆ.',
    'sales': 'ಇಂದು {n} ಬಿಲ್‌ಗಳಲ್ಲಿ {a} ಮಾರಾಟವಾಗಿದೆ.',
    'modes': 'ನಗದು {a}, ಯುಪಿಐ {b}, ಬಾಕಿ {c}.',
    'items': 'ಮಾರಾಟವಾದ ವಸ್ತುಗಳು: {list}.',
    'udhaar': 'ಬಾಕಿ ನೀಡಿದ್ದು: {list}.',
    'payments': 'ಸ್ವೀಕರಿಸಿದ ಹಣ: {list}.',
    'purchases': 'ಖರೀದಿಸಿದ ಸ್ಟಾಕ್: {list}.',
    'stock': 'ಸ್ಟಾಕ್ ಬದಲಾವಣೆಗಳು: {list}.',
    'expenses': 'ಒಟ್ಟು ಖರ್ಚು {a}: {list}.',
    'cancelled_one': '1 ಬಿಲ್ ರದ್ದಾಗಿದೆ.',
    'cancelled': '{n} ಬಿಲ್‌ಗಳು ರದ್ದಾಗಿವೆ.',
    'edited_one': '1 ಬಿಲ್ ತಿದ್ದುಪಡಿ ಮಾಡಲಾಗಿದೆ.',
    'edited': '{n} ಬಿಲ್‌ಗಳನ್ನು ತಿದ್ದುಪಡಿ ಮಾಡಲಾಗಿದೆ.',
    'products': 'ಹೊಸ ವಸ್ತುಗಳು: {list}.',
    'customers': 'ಹೊಸ ಗ್ರಾಹಕರು: {list}.',
    'low': 'ಸ್ಟಾಕ್ ಕಡಿಮೆ ಇದೆ: {list}.',
    'profit': 'ಲಾಭ {a}.',
    'estimate': 'ಅಂದಾಜು ಲಾಭ {a}. ಕೆಲವು ಖರೀದಿ ಬೆಲೆಗಳು ಇಲ್ಲ.',
    'more': 'ಮತ್ತು {n} ಇನ್ನಷ್ಟು',
    'quiet': 'ಇಂದು ಏನೂ ದಾಖಲಾಗಿಲ್ಲ.',
  },
  'ml': {
    'sales_one': 'ഇന്ന് 1 ബില്ലിൽ {a} വിൽപ്പന നടന്നു.',
    'sales': 'ഇന്ന് {n} ബില്ലുകളിൽ {a} വിൽപ്പന നടന്നു.',
    'modes': 'പണം {a}, യുപിഐ {b}, കടം {c}.',
    'items': 'വിറ്റ സാധനങ്ങൾ: {list}.',
    'udhaar': 'കടം നൽകിയത്: {list}.',
    'payments': 'ലഭിച്ച തുക: {list}.',
    'purchases': 'വാങ്ങിയ സ്റ്റോക്ക്: {list}.',
    'stock': 'സ്റ്റോക്ക് മാറ്റങ്ങൾ: {list}.',
    'expenses': 'ആകെ ചെലവ് {a}: {list}.',
    'cancelled_one': '1 ബിൽ റദ്ദാക്കി.',
    'cancelled': '{n} ബില്ലുകൾ റദ്ദാക്കി.',
    'edited_one': '1 ബിൽ തിരുത്തി.',
    'edited': '{n} ബില്ലുകൾ തിരുത്തി.',
    'products': 'പുതിയ സാധനങ്ങൾ: {list}.',
    'customers': 'പുതിയ ഇടപാടുകാർ: {list}.',
    'low': 'സ്റ്റോക്ക് കുറവാണ്: {list}.',
    'profit': 'ലാഭം {a}.',
    'estimate': 'ഏകദേശ ലാഭം {a}. ചില വാങ്ങൽ വിലകൾ ലഭ്യമല്ല.',
    'more': 'കൂടാതെ {n} എണ്ണം കൂടി',
    'quiet': 'ഇന്ന് ഒന്നും രേഖപ്പെടുത്തിയിട്ടില്ല.',
  },
  'pa': {
    'sales_one': 'ਅੱਜ 1 ਬਿੱਲ ਵਿੱਚ {a} ਦੀ ਵਿਕਰੀ ਹੋਈ।',
    'sales': 'ਅੱਜ {n} ਬਿੱਲਾਂ ਵਿੱਚ {a} ਦੀ ਵਿਕਰੀ ਹੋਈ।',
    'modes': 'ਨਕਦ {a}, ਯੂਪੀਆਈ {b}, ਉਧਾਰ {c}।',
    'items': 'ਵਿਕਿਆ ਹੋਇਆ ਸਮਾਨ: {list}।',
    'udhaar': 'ਉਧਾਰ ਦਿੱਤਾ: {list}।',
    'payments': 'ਪੈਸੇ ਮਿਲੇ: {list}।',
    'purchases': 'ਖਰੀਦਿਆ ਹੋਇਆ ਸਟਾਕ: {list}।',
    'stock': 'ਸਟਾਕ ਬਦਲਾਅ: {list}।',
    'expenses': 'ਕੁੱਲ ਖਰਚਾ {a}: {list}।',
    'cancelled_one': '1 ਬਿੱਲ ਰੱਦ ਹੋਇਆ।',
    'cancelled': '{n} ਬਿੱਲ ਰੱਦ ਹੋਏ।',
    'edited_one': '1 ਬਿੱਲ ਬਦਲਿਆ ਗਿਆ।',
    'edited': '{n} ਬਿੱਲ ਬਦਲੇ ਗਏ।',
    'products': 'ਨਵੀਆਂ ਚੀਜ਼ਾਂ: {list}।',
    'customers': 'ਨਵੇਂ ਗਾਹਕ: {list}।',
    'low': 'ਸਟਾਕ ਘੱਟ ਹੈ: {list}।',
    'profit': 'ਮੁਨਾਫ਼ਾ {a} ਹੈ।',
    'estimate': 'ਅੰਦਾਜ਼ਨ ਮੁਨਾਫ਼ਾ {a} ਹੈ। ਕੁਝ ਖਰੀਦ ਭਾਅ ਨਹੀਂ ਹਨ।',
    'more': 'ਅਤੇ {n} ਹੋਰ',
    'quiet': 'ਅੱਜ ਕੁਝ ਦਰਜ ਨਹੀਂ ਹੋਇਆ।',
  },
  'or': {
    'sales_one': 'ଆଜି 1 ବିଲରେ {a} ବିକ୍ରି ହୋଇଛି।',
    'sales': 'ଆଜି {n} ବିଲରେ {a} ବିକ୍ରି ହୋଇଛି।',
    'modes': 'ନଗଦ {a}, ୟୁପିଆଇ {b}, ବାକି {c}।',
    'items': 'ବିକ୍ରି ହୋଇଥିବା ଜିନିଷ: {list}।',
    'udhaar': 'ବାକି ଦିଆଯାଇଛି: {list}।',
    'payments': 'ଟଙ୍କା ମିଳିଛି: {list}।',
    'purchases': 'କିଣାଯାଇଥିବା ଷ୍ଟକ୍: {list}।',
    'stock': 'ଷ୍ଟକ୍ ପରିବର୍ତ୍ତନ: {list}।',
    'expenses': 'ମୋଟ ଖର୍ଚ୍ଚ {a}: {list}।',
    'cancelled_one': '1 ବିଲ୍ ବାତିଲ୍ ହୋଇଛି।',
    'cancelled': '{n} ବିଲ୍ ବାତିଲ୍ ହୋଇଛି।',
    'edited_one': '1 ବିଲ୍ ବଦଳାଯାଇଛି।',
    'edited': '{n} ବିଲ୍ ବଦଳାଯାଇଛି।',
    'products': 'ନୂଆ ଜିନିଷ: {list}।',
    'customers': 'ନୂଆ ଗ୍ରାହକ: {list}।',
    'low': 'ଷ୍ଟକ୍ କମ୍ ଅଛି: {list}।',
    'profit': 'ଲାଭ {a}।',
    'estimate': 'ଆନୁମାନିକ ଲାଭ {a}। କିଛି କିଣା ଦାମ୍ ନାହିଁ।',
    'more': 'ଏବଂ ଆଉ {n}ଟି',
    'quiet': 'ଆଜି କିଛି ନথিଭୁକ୍ତ ହୋଇନାହିଁ।',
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
        say(report.billCount == 1 ? 'sales_one' : 'sales', {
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
    out.add(
      say(report.cancelledBills == 1 ? 'cancelled_one' : 'cancelled', {
        'n': '${report.cancelledBills}',
      }),
    );
  }
  if (report.editedBills > 0) {
    out.add(
      say(report.editedBills == 1 ? 'edited_one' : 'edited', {
        'n': '${report.editedBills}',
      }),
    );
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
