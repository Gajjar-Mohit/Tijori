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
    this.storeId = '',
    this.dayKey = '',
    this.dataVersion = '',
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

  /// Cache scoping metadata: any data change in the store bumps [dataVersion]
  /// so cached audio is reused until something actually changes.
  final String storeId;
  final String dayKey;
  final String dataVersion;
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
    'greeting': "Namaste! Here's a quick look at how your shop did today.",
    'sales_one': 'You made {a} from 1 bill so far',
    'sales': 'You made {a} across {n} bills so far',
    'mode_only_cash': ' — all of it came in cash, nice and simple!',
    'mode_only_upi': ' — all of it came through UPI.',
    'mode_only_udhaar': ' — all of it went on udhaar.',
    'modes_prefix': '. Out of that, {parts}.',
    'cash_part': '{a} in cash',
    'upi_part': '{a} on UPI',
    'udhaar_part': '{a} on udhaar',
    'items': 'What moved today: {list}.',
    'udhaar': 'On khata, you gave udhaar to {list}.',
    'payments': 'Good news — payments came in from {list}.',
    'purchases': 'You also brought in stock from {list}.',
    'stock': 'Stock updates today: {list}.',
    'expenses': 'On expenses, you spent {a} total — {list}.',
    'cancelled_one': 'Just to note, 1 bill was cancelled.',
    'cancelled': 'Just to note, {n} bills were cancelled.',
    'edited_one': '1 bill was edited.',
    'edited': '{n} bills were edited.',
    'products': 'You added new items: {list}.',
    'customers': 'You welcomed new customers: {list}.',
    'low': 'Quick heads up, {list} are running low — good to restock soon.',
    'profit': "And your profit for today looks like {a}. Well done!",
    'estimate': "Your profit is roughly {a} — just an estimate, since a few cost prices aren't added yet.",
    'more': 'and {n} more',
    'quiet': "Namaste! It's been a calm day so far, nothing recorded yet. Tap the mic anytime to log your first bill.",
    'closing': 'Take care, and wishing you great business!',
  },
  'hi': {
    'greeting': 'नमस्ते जी! चलिए देखते हैं आज दुकान का हाल कैसा रहा।',
    'sales_one': 'आज 1 बिल में {a} की बिक्री हुई है',
    'sales': 'आज {n} बिलों में कुल {a} की बिक्री हुई है',
    'mode_only_cash': ' — और पूरा पैसा नकद आया, बहुत बढ़िया!',
    'mode_only_upi': ' — पूरा पैसा यूपीआई से आया है।',
    'mode_only_udhaar': ' — पूरा अमाउंट उधार में गया है।',
    'modes_prefix': '। इसमें से {parts}।',
    'cash_part': '{a} नकद',
    'upi_part': '{a} यूपीआई से',
    'udhaar_part': '{a} उधार',
    'items': 'आज ये सामान बिका: {list}।',
    'udhaar': 'खाते की बात करें तो उधार दिया गया: {list}।',
    'payments': 'अच्छी बात, आज पैसे मिले: {list}।',
    'purchases': 'आज नया माल आया: {list} से।',
    'stock': 'स्टॉक में बदलाव: {list}।',
    'expenses': 'आज कुल खर्च {a} हुआ — {list}।',
    'cancelled_one': 'ध्यान रहे, 1 बिल रद्द हुआ।',
    'cancelled': 'ध्यान रहे, {n} बिल रद्द हुए।',
    'edited_one': '1 बिल बदला गया।',
    'edited': '{n} बिल बदले गए।',
    'products': 'नया सामान जोड़ा गया: {list}।',
    'customers': 'नए ग्राहक जुड़े: {list}।',
    'low': 'एक ज़रूरी बात, {list} का स्टॉक कम हो रहा है — जल्दी मंगवा लीजिए।',
    'profit': 'और आज का मुनाफ़ा {a} रहा। शाबाश!',
    'estimate': 'आज अंदाज़न मुनाफ़ा {a} दिख रहा है — कुछ खरीद भाव बाकी हैं, इसलिए ये अनुमान है।',
    'more': 'और {n} अन्य',
    'quiet': 'नमस्ते जी! आज अभी तक कुछ दर्ज नहीं हुआ है। जब भी ज़रूरत हो, माइक दबाकर पहला बिल बना लीजिए।',
    'closing': 'ध्यान रखिए, और आपका कारोबार खूब चले!',
  },
  'gu': {
    'greeting': 'નમસ્તે! ચાલો જોઈએ આજે દુકાનનો હિસાબ કેવો રહ્યો.',
    'sales_one': 'આજે 1 બિલમાં {a} નું વેચાણ થયું છે',
    'sales': 'આજે {n} બિલમાં કુલ {a} નું વેચાણ થયું છે',
    'mode_only_cash': ' — અને બધા જ પૈસા રોકડા મળ્યા છે, સરસ!',
    'mode_only_upi': ' — બધા પૈસા યુપીઆઈથી આવ્યા છે.',
    'mode_only_udhaar': ' — આ બધું ઉધાર પર ગયું છે.',
    'modes_prefix': '. એમાંથી {parts}.',
    'cash_part': '{a} રોકડા',
    'upi_part': '{a} યુપીઆઈથી',
    'udhaar_part': '{a} ઉધાર',
    'items': 'આજે વેચાયેલો સામાન: {list}.',
    'udhaar': 'ખાતામાં આજે ઉધાર આપ્યું: {list}.',
    'payments': 'સારા સમાચાર, આજે પૈસા મળ્યા: {list}.',
    'purchases': 'આજે માલ ખરીદ્યો: {list} પાસેથી.',
    'stock': 'સ્ટોકમાં ફેરફાર: {list}.',
    'expenses': 'આજે કુલ ખર્ચ {a} થયો — {list}.',
    'cancelled_one': 'એક ખાસ નોંધ, 1 બિલ રદ થયું છે.',
    'cancelled': 'એક ખાસ નોંધ, {n} બિલ રદ થયા છે.',
    'edited_one': '1 બિલ સુધાર્યું છે.',
    'edited': '{n} બિલ સુધાર્યા છે.',
    'products': 'નવો સામાન ઉમેર્યો: {list}.',
    'customers': 'નવા ગ્રાહક જોડાયા: {list}.',
    'low': 'ધ્યાન આપજો, {list} નો સ્ટોક ઓછો થઈ રહ્યો છે — જલ્દી મંગાવી લેજો.',
    'profit': 'અને આજે નફો {a} થયો છે. બહુ સરસ!',
    'estimate':
        'આજે અંદાજે નફો {a} લાગે છે — અમુક ખરીદ ભાવ બાકી હોવાથી આ અંદાજ છે.',
    'more': 'અને બીજા {n}',
    'quiet': 'નમસ્તે! આજે હજુ કંઈ નોંધાયું નથી. જ્યારે પણ તૈયાર હો, માઈક દબાવીને પહેલું બિલ બનાવી લો.',
    'closing': 'ધ્યાન રાખજો, અને ધંધો ખૂબ સારો ચાલે!',
  },
  'mr': {
    'greeting': 'नमस्कार! चला पाहूया आज दुकानाचा दिवस कसा गेला.',
    'sales_one': 'आज 1 बिलात {a} ची विक्री झाली आहे',
    'sales': 'आज {n} बिलांत एकूण {a} ची विक्री झाली आहे',
    'mode_only_cash': ' — आणि सगळे पैसे रोख मिळाले, छान!',
    'mode_only_upi': ' — सगळे पैसे यूपीआयने आले आहेत.',
    'mode_only_udhaar': ' — सगळी रक्कम उधार गेली आहे.',
    'modes_prefix': '. त्यात {parts}.',
    'cash_part': '{a} रोख',
    'upi_part': '{a} यूपीआय',
    'udhaar_part': '{a} उधार',
    'items': 'आज विकलेले साहित्य: {list}.',
    'udhaar': 'खात्यात उधार दिले: {list}.',
    'payments': 'छान बातमी, पैसे मिळाले: {list}.',
    'purchases': 'नवीन माल घेतला: {list} कडून.',
    'stock': 'स्टॉक बदल: {list}.',
    'expenses': 'आज एकूण खर्च {a} झाला — {list}.',
    'cancelled_one': '1 बिल रद्द झाले.',
    'cancelled': '{n} बिले रद्द झाली.',
    'edited_one': '1 बिल बदलले.',
    'edited': '{n} बिले बदलली.',
    'products': 'नवीन वस्तू: {list}.',
    'customers': 'नवीन ग्राहक: {list}.',
    'low': 'लक्षात ठेवा, {list} चा स्टॉक कमी आहे — लवकर मागवून घ्या.',
    'profit': 'आणि आज नफा {a} झाला. छान काम!',
    'estimate': 'अंदाजे नफा {a} आहे — काही खरेदी भाव भरायचे बाकी आहेत.',
    'more': 'आणि आणखी {n}',
    'quiet': 'नमस्कार! आज अजून काही नोंदवले गेले नाही. पहिले बिल करण्यासाठी माइक दाबा.',
    'closing': 'काळजी घ्या, तुमचा व्यवसाय उत्तम चालो!',
  },
  'bn': {
    'greeting': 'নমস্কার! চলুন দেখে নিই আজ দোকানের দিনটা কেমন গেল।',
    'sales_one': 'আজ 1টি বিলে {a} বিক্রি হয়েছে',
    'sales': 'আজ {n}টি বিলে মোট {a} বিক্রি হয়েছে',
    'mode_only_cash': ' — পুরো টাকাই নগদে এসেছে, দারুণ!',
    'mode_only_upi': ' — পুরো টাকাই ইউপিআই-তে এসেছে।',
    'mode_only_udhaar': ' — পুরো টাকাই বাকিতে গেছে।',
    'modes_prefix': '। এর মধ্যে {parts}।',
    'cash_part': '{a} নগদ',
    'upi_part': '{a} ইউপিআই',
    'udhaar_part': '{a} বাকি',
    'items': 'আজ বিক্রি হয়েছে: {list}।',
    'udhaar': 'খাতায় বাকি দেওয়া হয়েছে: {list}।',
    'payments': 'ভালো খবর, টাকা পাওয়া গেছে: {list}।',
    'purchases': 'মাল কেনা হয়েছে: {list} থেকে।',
    'stock': 'স্টক পরিবর্তন: {list}।',
    'expenses': 'আজ মোট খরচ {a} — {list}।',
    'cancelled_one': '1টি বিল বাতিল হয়েছে।',
    'cancelled': '{n}টি বিল বাতিল হয়েছে।',
    'edited_one': '1টি বিল বদলানো হয়েছে।',
    'edited': '{n}টি বিল বদলানো হয়েছে।',
    'products': 'নতুন পণ্য: {list}।',
    'customers': 'নতুন গ্রাহক: {list}।',
    'low': 'একটু খেয়াল রাখবেন, {list} এর স্টক কমে এসেছে।',
    'profit': 'আজ লাভ হয়েছে {a}। খুব ভালো!',
    'estimate': 'আনুমানিক লাভ {a} — কিছু কেনা দাম এখনো দেওয়া হয়নি।',
    'more': 'এবং আরও {n}টি',
    'quiet': 'নমস্কার! আজ এখনো কিছু নথিভুক্ত হয়নি। প্রথম বিল করতে মাইক চাপুন।',
    'closing': 'ভালো থাকবেন, ব্যবসা খুব ভালো চলুক!',
  },
  'ta': {
    'greeting': 'வணக்கம்! இன்று உங்கள் கடையில் என்ன நடந்தது என்று பார்ப்போம்.',
    'sales_one': 'இன்று 1 பில்லில் {a} விற்பனை ஆகியுள்ளது',
    'sales': 'இன்று {n} பில்களில் மொத்தம் {a} விற்பனை ஆகியுள்ளது',
    'mode_only_cash': ' — முழுவதும் ரொக்கமாக வந்துள்ளது, அருமை!',
    'mode_only_upi': ' — முழுவதும் யூபிஐ மூலம் வந்துள்ளது.',
    'mode_only_udhaar': ' — முழுவதும் கடனாகப் பதிவு செய்யப்பட்டுள்ளது.',
    'modes_prefix': '. அதில் {parts}.',
    'cash_part': '{a} ரொக்கம்',
    'upi_part': '{a} யூபிஐ',
    'udhaar_part': '{a} கடன்',
    'items': 'இன்று விற்ற பொருட்கள்: {list}.',
    'udhaar': 'கடன் கொடுத்தது: {list}.',
    'payments': 'நல்ல செய்தி, பெற்ற தொகை: {list}.',
    'purchases': 'சரக்கு வாங்கியது: {list}.',
    'stock': 'இருப்பு மாற்றம்: {list}.',
    'expenses': 'இன்று மொத்த செலவு {a} — {list}.',
    'cancelled_one': '1 பில் ரத்து செய்யப்பட்டது.',
    'cancelled': '{n} பில்கள் ரத்து செய்யப்பட்டன.',
    'edited_one': '1 பில் திருத்தப்பட்டது.',
    'edited': '{n} பில்கள் திருத்தப்பட்டன.',
    'products': 'புதிய பொருட்கள்: {list}.',
    'customers': 'புதிய வாடிக்கையாளர்கள்: {list}.',
    'low': 'கவனம், {list} இருப்பு குறைவாக உள்ளது — விரைவில் நிரப்புங்கள்.',
    'profit': 'இன்று லாபம் {a}. நன்றாக செய்தீர்கள்!',
    'estimate': 'மதிப்பிடப்பட்ட லாபம் {a} — சில கொள்முதல் விலைகள் இல்லை.',
    'more': 'மற்றும் {n} கூடுதல்',
    'quiet': 'வணக்கம்! இன்று இன்னும் எதுவும் பதிவு செய்யப்படவில்லை.',
    'closing': 'நலம் காக்கவும், வியாபாரம் சிறக்க வாழ்த்துகள்!',
  },
  'te': {
    'greeting': 'నమస్కారం! ఈరోజు మీ షాపులో ఏం జరిగిందో చూద్దాం.',
    'sales_one': 'ఈరోజు 1 బిల్లులో {a} అమ్మకాలు జరిగాయి',
    'sales': 'ఈరోజు {n} బిల్లులలో మొత్తం {a} అమ్మకాలు జరిగాయి',
    'mode_only_cash': ' — అంతా నగదులోనే వచ్చింది, చాలా బాగుంది!',
    'mode_only_upi': ' — అంతా యూపీఐ ద్వారానే వచ్చింది.',
    'mode_only_udhaar': ' — అంతా అప్పుపై వెళ్లింది.',
    'modes_prefix': '. అందులో {parts}.',
    'cash_part': '{a} నగదు',
    'upi_part': '{a} యూపీఐ',
    'udhaar_part': '{a} అప్పు',
    'items': 'అమ్మిన వస్తువులు: {list}.',
    'udhaar': 'అప్పు ఇచ్చినవి: {list}.',
    'payments': 'మంచి వార్త, అందిన డబ్బు: {list}.',
    'purchases': 'కొనుగోలు చేసిన స్టాక్: {list}.',
    'stock': 'స్టాక్ మార్పులు: {list}.',
    'expenses': 'ఈరోజు మొత్తం ఖర్చు {a} — {list}.',
    'cancelled_one': '1 బిల్లు రద్దయింది.',
    'cancelled': '{n} బిల్లులు రద్దయ్యాయి.',
    'edited_one': '1 బిల్లు సవరించబడింది.',
    'edited': '{n} బిల్లులు సవరించబడ్డాయి.',
    'products': 'కొత్త వస్తువులు: {list}.',
    'customers': 'కొత్త కస్టమర్లు: {list}.',
    'low': 'జాగ్రత్త, {list} స్టాక్ తగ్గుతోంది — త్వరలో తెప్పించండి.',
    'profit': 'ఈరోజు లాభం {a}. చాలా బాగుంది!',
    'estimate': 'అంచనా లాభం {a} — కొన్ని కొనుగోలు ధరలు ఇంకా వేయలేదు.',
    'more': 'మరియు {n} అదనపు',
    'quiet': 'నమస్కారం! ఈరోజు ఇంకా ఏమీ నమోదు కాలేదు.',
    'closing': 'జాగ్రత్తగా ఉండండి, వ్యాపారం బాగా సాగాలి!',
  },
  'kn': {
    'greeting': 'ನಮಸ್ಕಾರ! ಇಂದು ನಿಮ್ಮ ಅಂಗಡಿಯಲ್ಲಿ ಹೇಗಿತ್ತು ನೋಡೋಣ.',
    'sales_one': 'ಇಂದು 1 ಬಿಲ್‌ನಲ್ಲಿ {a} ಮಾರಾಟವಾಗಿದೆ',
    'sales': 'ಇಂದು {n} ಬಿಲ್‌ಗಳಲ್ಲಿ ಒಟ್ಟು {a} ಮಾರಾಟವಾಗಿದೆ',
    'mode_only_cash': ' — ಎಲ್ಲಾ ನಗದು ರೂಪದಲ್ಲೇ ಬಂದಿದೆ, ತುಂಬಾ ಚೆನ್ನಾಗಿದೆ!',
    'mode_only_upi': ' — ಎಲ್ಲಾ ಯುಪಿಐ ಮೂಲಕ ಬಂದಿದೆ.',
    'mode_only_udhaar': ' — ಎಲ್ಲಾ ಬಾಕಿಗೆ ಹೋಗಿದೆ.',
    'modes_prefix': '. ಅದರಲ್ಲಿ {parts}.',
    'cash_part': '{a} ನಗದು',
    'upi_part': '{a} ಯುಪಿಐ',
    'udhaar_part': '{a} ಬಾಕಿ',
    'items': 'ಮಾರಾಟವಾದ ವಸ್ತುಗಳು: {list}.',
    'udhaar': 'ಬಾಕಿ ನೀಡಿದ್ದು: {list}.',
    'payments': 'ಒಳ್ಳೆಯ ಸುದ್ದಿ, ಹಣ ಬಂದಿದೆ: {list}.',
    'purchases': 'ಖರೀದಿಸಿದ ಸ್ಟಾಕ್: {list}.',
    'stock': 'ಸ್ಟಾಕ್ ಬದಲಾವಣೆ: {list}.',
    'expenses': 'ಇಂದು ಒಟ್ಟು ಖರ್ಚು {a} — {list}.',
    'cancelled_one': '1 ಬಿಲ್ ರದ್ದಾಗಿದೆ.',
    'cancelled': '{n} ಬಿಲ್‌ಗಳು ರದ್ದಾಗಿವೆ.',
    'edited_one': '1 ಬಿಲ್ ತಿದ್ದುಪಡಿ ಮಾಡಲಾಗಿದೆ.',
    'edited': '{n} ಬಿಲ್‌ಗಳನ್ನು ತಿದ್ದುಪಡಿ ಮಾಡಲಾಗಿದೆ.',
    'products': 'ಹೊಸ ವಸ್ತುಗಳು: {list}.',
    'customers': 'ಹೊಸ ಗ್ರಾಹಕರು: {list}.',
    'low': 'ಗಮನಿಸಿ, {list} ಸ್ಟಾಕ್ ಕಡಿಮೆಯಾಗಿದೆ.',
    'profit': 'ಇಂದು ಲಾಭ {a}. ಶಭಾಷ್!',
    'estimate': 'ಅಂದಾಜು ಲಾಭ {a} — ಕೆಲವು ಖರೀದಿ ಬೆಲೆಗಳು ಇನ್ನೂ ಸೇರಿಸಿಲ್ಲ.',
    'more': 'ಮತ್ತು {n} ಇನ್ನಷ್ಟು',
    'quiet': 'ನಮಸ್ಕಾರ! ಇಂದು ಇನ್ನೂ ಏನೂ ದಾಖಲಾಗಿಲ್ಲ.',
    'closing': 'ಕಾಳಜಿ ವಹಿಸಿ, ವ್ಯಾಪಾರ ಚೆನ್ನಾಗಿ ನಡೆಯಲಿ!',
  },
  'ml': {
    'greeting': 'നമസ്കാരം! ഇന്ന് കടയിലെ കാര്യങ്ങൾ എങ്ങനെയുണ്ടെന്ന് നോക്കാം.',
    'sales_one': 'ഇന്ന് 1 ബില്ലിൽ {a} വിൽപ്പന നടന്നു',
    'sales': 'ഇന്ന് {n} ബില്ലുകളിൽ ആകെ {a} വിൽപ്പന നടന്നു',
    'mode_only_cash': ' — മുഴുവനും പണമായി തന്നെയാണ് കിട്ടിയത്, നന്നായി!',
    'mode_only_upi': ' — മുഴുവനും യുപിഐ വഴിയാണ് കിട്ടിയത്.',
    'mode_only_udhaar': ' — മുഴുവനും കടമായി നൽകി.',
    'modes_prefix': '. അതിൽ {parts}.',
    'cash_part': '{a} പണം',
    'upi_part': '{a} യുപിഐ',
    'udhaar_part': '{a} കടം',
    'items': 'വിറ്റ സാധനങ്ങൾ: {list}.',
    'udhaar': 'കടം നൽകിയത്: {list}.',
    'payments': 'സന്തോഷവാർത്ത, പണം കിട്ടി: {list}.',
    'purchases': 'വാങ്ങിയ സ്റ്റോക്ക്: {list}.',
    'stock': 'സ്റ്റോക്ക് മാറ്റം: {list}.',
    'expenses': 'ആകെ ചെലവ് {a} — {list}.',
    'cancelled_one': '1 ബിൽ റദ്ദാക്കി.',
    'cancelled': '{n} ബില്ലുകൾ റദ്ദാക്കി.',
    'edited_one': '1 ബിൽ തിരുത്തി.',
    'edited': '{n} ബില്ലുകൾ തിരുത്തി.',
    'products': 'പുതിയ സാധനങ്ങൾ: {list}.',
    'customers': 'പുതിയ ഇടപാടുകാർ: {list}.',
    'low': 'ശ്രദ്ധിക്കുക, {list} സ്റ്റോക്ക് കുറഞ്ഞിരിക്കുന്നു.',
    'profit': 'ഇന്ന് ലാഭം {a}. മികച്ചത്!',
    'estimate': 'ഏകദേശ ലാഭം {a} — ചില വാങ്ങൽ വിലകൾ ചേർത്തിട്ടില്ല.',
    'more': 'കൂടാതെ {n} എണ്ണം കൂടി',
    'quiet': 'നമസ്കാരം! ഇന്ന് ഇതുവരെ ഒന്നും രേഖപ്പെടുത്തിയിട്ടില്ല.',
    'closing': 'കരുതലോടിരിക്കുക, നല്ല വ്യാപാരം ആശംസിക്കുന്നു!',
  },
  'pa': {
    'greeting': 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ ਜੀ! ਆਓ ਦੇਖੀਏ ਅੱਜ ਦੁਕਾਨ ਦਾ ਹਾਲ ਕਿਹੋ ਜਿਹਾ ਰਿਹਾ।',
    'sales_one': 'ਅੱਜ 1 ਬਿੱਲ ਵਿੱਚ {a} ਦੀ ਵਿਕਰੀ ਹੋਈ ਹੈ',
    'sales': 'ਅੱਜ {n} ਬਿੱਲਾਂ ਵਿੱਚ ਕੁੱਲ {a} ਦੀ ਵਿਕਰੀ ਹੋਈ ਹੈ',
    'mode_only_cash': ' — ਸਾਰੇ ਪੈਸੇ ਨਕਦ ਆਏ, ਬਹੁਤ ਵਧੀਆ!',
    'mode_only_upi': ' — ਸਾਰੇ ਪੈਸੇ ਯੂਪੀਆਈ ਰਾਹੀਂ ਆਏ ਹਨ।',
    'mode_only_udhaar': ' — ਸਾਰੀ ਰਕਮ ਉਧਾਰ ਗਈ ਹੈ।',
    'modes_prefix': '। ਇਸ ਵਿੱਚੋਂ {parts}।',
    'cash_part': '{a} ਨਕਦ',
    'upi_part': '{a} ਯੂਪੀਆਈ',
    'udhaar_part': '{a} ਉਧਾਰ',
    'items': 'ਅੱਜ ਵਿਕਿਆ ਸਮਾਨ: {list}।',
    'udhaar': 'ਉਧਾਰ ਦਿੱਤਾ: {list}।',
    'payments': 'ਚੰਗੀ ਖ਼ਬਰ, ਪੈਸੇ ਮਿਲੇ: {list}।',
    'purchases': 'ਖਰੀਦਿਆ ਸਮਾਨ: {list}।',
    'stock': 'ਸਟਾਕ ਬਦਲਾਅ: {list}।',
    'expenses': 'ਕੁੱਲ ਖਰਚਾ {a} — {list}।',
    'cancelled_one': '1 ਬਿੱਲ ਰੱਦ ਹੋਇਆ।',
    'cancelled': '{n} ਬਿੱਲ ਰੱਦ ਹੋਏ।',
    'edited_one': '1 ਬਿੱਲ ਬਦਲਿਆ ਗਿਆ।',
    'edited': '{n} ਬਿੱਲ ਬਦਲੇ ਗਏ।',
    'products': 'ਨਵੀਆਂ ਚੀਜ਼ਾਂ: {list}।',
    'customers': 'ਨਵੇਂ ਗਾਹਕ: {list}।',
    'low': 'ਧਿਆਨ ਦਿਓ, {list} ਦਾ ਸਟਾਕ ਘੱਟ ਹੋ ਰਿਹਾ ਹੈ।',
    'profit': 'ਅੱਜ ਮੁਨਾਫ਼ਾ {a} ਰਿਹਾ। ਸ਼ਾਬਾਸ਼!',
    'estimate': 'ਅੰਦਾਜ਼ਨ ਮੁਨਾਫ਼ਾ {a} ਹੈ — ਕੁਝ ਖਰੀਦ ਭਾਅ ਬਾਕੀ ਹਨ।',
    'more': 'ਅਤੇ {n} ਹੋਰ',
    'quiet': 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ ਜੀ! ਅੱਜ ਹਾਲੇ ਕੁਝ ਦਰਜ ਨਹੀਂ ਹੋਇਆ।',
    'closing': 'ਖ਼ਿਆਲ ਰੱਖੋ, ਕੰਮ ਖ਼ੂਬ ਚੱਲੇ!',
  },
  'or': {
    'greeting': 'ନମସ୍କାର! ଚାଲନ୍ତୁ ଦେଖିବା ଆଜି ଦୋକାନ କିପରି ଚାଲିଲା।',
    'sales_one': 'ଆଜି 1 ବିଲରେ {a} ବିକ୍ରି ହୋଇଛି',
    'sales': 'ଆଜି {n} ବିଲରେ ମୋଟ {a} ବିକ୍ରି ହୋଇଛି',
    'mode_only_cash': ' — ସବୁ ଟଙ୍କା ନଗଦ ଆସିଛି, ବହୁତ ଭଲ!',
    'mode_only_upi': ' — ସବୁ ଟଙ୍କା ୟୁପିଆଇରେ ଆସିଛି।',
    'mode_only_udhaar': ' — ସବୁ ବାକିରେ ଯାଇଛି।',
    'modes_prefix': '। ଏଥିରୁ {parts}।',
    'cash_part': '{a} ନଗଦ',
    'upi_part': '{a} ୟୁପିଆଇ',
    'udhaar_part': '{a} ବାକି',
    'items': 'ବିକ୍ରି ହୋଇଥିବା ଜିନିଷ: {list}।',
    'udhaar': 'ବାକି ଦିଆଯାଇଛି: {list}।',
    'payments': 'ଭଲ ଖବର, ଟଙ୍କା ମିଳିଛି: {list}।',
    'purchases': 'କିଣାଯାଇଥିବା ଷ୍ଟକ୍: {list}।',
    'stock': 'ଷ୍ଟକ୍ ପରିବର୍ତ୍ତନ: {list}।',
    'expenses': 'ମୋଟ ଖର୍ଚ୍ଚ {a} — {list}।',
    'cancelled_one': '1 ବିଲ୍ ବାତିଲ୍ ହୋଇଛି।',
    'cancelled': '{n} ବିଲ୍ ବାତିଲ୍ ହୋଇଛି।',
    'edited_one': '1 ବିଲ୍ ବଦଳାଯାଇଛି।',
    'edited': '{n} ବିଲ୍ ବଦଳାଯାଇଛି।',
    'products': 'ନୂଆ ଜିନିଷ: {list}।',
    'customers': 'ନୂଆ ଗ୍ରାହକ: {list}।',
    'low': 'ଧ୍ୟାନ ଦିଅନ୍ତୁ, {list} ଷ୍ଟକ୍ କମିଯାଇଛି।',
    'profit': 'ଆଜି ଲାଭ {a}। ବହୁତ ଭଲ!',
    'estimate': 'ଆନୁମାନିକ ଲାଭ {a} — କିଛି କିଣା ଦାମ୍ ବାକି ଅଛି।',
    'more': 'ଏବଂ ଆଉ {n}ଟି',
    'quiet': 'ନମସ୍କାର! ଆଜି ଏଯାଏଁ କିଛି ନଥିଭୁକ୍ତ ହୋଇନାହିଁ।',
    'closing': 'ଭଲରେ ରୁହନ୍ତୁ, ବ୍ୟବସାୟ ଭଲ ଚାଲୁ!',
  },
};

/// Builds a warm, conversational daily summary script.
/// Long lists name the first [listLimit] entries and count the rest, so no
/// category is dropped while the audio stays natural, short and cheap.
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

  final body = <String>[];
  if (report.billCount > 0 || report.totalSalesPaise != 0) {
    final salesLead = say(report.billCount == 1 ? 'sales_one' : 'sales', {
      'a': formatInr(report.totalSalesPaise),
      'n': '${report.billCount}',
    });
    final hasCash = report.cashPaise > 0;
    final hasUpi = report.upiPaise > 0;
    final hasUdhaar = report.udhaarPaise > 0;
    final nonZeroCount =
        (hasCash ? 1 : 0) + (hasUpi ? 1 : 0) + (hasUdhaar ? 1 : 0);
    if (nonZeroCount == 1) {
      final tail = hasCash
          ? say('mode_only_cash')
          : (hasUpi ? say('mode_only_upi') : say('mode_only_udhaar'));
      body.add('$salesLead$tail');
    } else if (nonZeroCount > 1) {
      final parts = [
        if (hasCash) say('cash_part', {'a': formatInr(report.cashPaise)}),
        if (hasUpi) say('upi_part', {'a': formatInr(report.upiPaise)}),
        if (hasUdhaar) say('udhaar_part', {'a': formatInr(report.udhaarPaise)}),
      ].join(', ');
      body.add('$salesLead${say('modes_prefix', {'parts': parts})}');
    } else {
      body.add('$salesLead.');
    }
  }
  void addList<T>(String key, List<T> items, String Function(T) label) {
    if (items.isNotEmpty) body.add(say(key, {'list': list(items, label)}));
  }

  addList('items', report.itemsSold, qty);
  addList('udhaar', report.udhaarGiven, money);
  addList('payments', report.paymentsReceived, money);
  addList('purchases', report.stockPurchases, money);
  addList('stock', report.stockAdded, qty);
  if (report.expenses.isNotEmpty) {
    final total = report.expenses.fold(0, (s, e) => s + e.paise);
    body.add(
      say('expenses', {
        'a': formatInr(total),
        'list': list(report.expenses, money),
      }),
    );
  }
  if (report.cancelledBills > 0) {
    body.add(
      say(report.cancelledBills == 1 ? 'cancelled_one' : 'cancelled', {
        'n': '${report.cancelledBills}',
      }),
    );
  }
  if (report.editedBills > 0) {
    body.add(
      say(report.editedBills == 1 ? 'edited_one' : 'edited', {
        'n': '${report.editedBills}',
      }),
    );
  }
  addList('products', report.newProducts, (s) => s);
  addList('customers', report.newCustomers, (s) => s);

  if (body.isEmpty) {
    final out = [say('quiet')];
    if (report.lowStock.isNotEmpty) {
      out.add(say('low', {'list': list(report.lowStock, (s) => s)}));
    }
    return out.join(' ');
  }

  final out = <String>[say('greeting'), ...body];
  if (report.lowStock.isNotEmpty) {
    out.add(say('low', {'list': list(report.lowStock, (s) => s)}));
  }
  if (report.billCount > 0) {
    out.add(
      say(report.profitIsEstimate ? 'estimate' : 'profit', {
        'a': formatInr(report.profitPaise),
      }),
    );
  }
  out.add(say('closing'));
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
