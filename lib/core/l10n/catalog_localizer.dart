import '../../l10n/app_localizations.dart';
import 'indic_transliterator.dart';

/// Translates known demo seed data, starter catalog items, ASR aliases, and
/// ledger labels offline using ARB strings + compact locale dictionaries, and
/// transliterates any remaining custom Latin/English names into the selected
/// Indian language's native script via [IndicTransliterator].
///
/// Canonical English stays in SQLite/Supabase; display text renders
/// immediately in the selected Indian language (zero network/AI calls).
abstract final class CatalogLocalizer {
  /// Translates/transliterates any user-entered text for display in [l10n].
  static String displayText(AppLocalizations l10n, String rawText) {
    return IndicTransliterator.transliterate(l10n.localeName, rawText);
  }

  static String productName(AppLocalizations l10n, String rawName) {
    final key = rawName.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

    // Core seed items (use ARB strings directly across all 13 locales).
    switch (key) {
      case 'aata' || 'atta' || 'aato' || 'wheat flour' || 'flour':
        return l10n.prodAata;
      case 'toor dal' ||
          'toor daal' ||
          'tuar dal' ||
          'tuar daal' ||
          'tuver dal' ||
          'tur dal':
        return l10n.prodToorDal;
      case 'jeera' || 'jira' || 'cumin':
        return l10n.prodJeera;
      case 'cheeni' || 'chini' || 'sugar' || 'shakkar' || 'shakar':
        return l10n.prodCheeni;
      case 'tel' || 'tail' || 'oil' || 'cooking oil':
        return l10n.prodTel;
      case 'moong dal' || 'moong daal' || 'mung dal' || 'mung daal':
        return l10n.prodMoongDal;
    }

    // Starter & common retail items across Indian locales.
    final lang = l10n.localeName.split('_').first;
    final map = _extraProducts[lang];
    if (map != null) {
      final hit = map[key];
      if (hit != null) return hit;
    }
    return IndicTransliterator.transliterate(l10n.localeName, rawName);
  }

  static String shopName(AppLocalizations l10n, String rawName) {
    if (rawName.trim() == 'Shree Ganesh Kirana') {
      return l10n.demoShopName;
    }
    return IndicTransliterator.transliterate(l10n.localeName, rawName);
  }

  static String customerName(AppLocalizations l10n, String rawName) {
    return switch (rawName.trim().toLowerCase()) {
      'ramesh patel' => l10n.custRameshPatel,
      'meena shah' => l10n.custMeenaShah,
      'iqbal bhai' => l10n.custIqbalBhai,
      _ => IndicTransliterator.transliterate(l10n.localeName, rawName),
    };
  }

  static String storeCategory(AppLocalizations l10n, String categoryKey) {
    return switch (categoryKey.trim().toLowerCase()) {
      'kirana' => l10n.storeKirana,
      'stationery' => l10n.storeStationery,
      'general' => l10n.storeGeneral,
      'medical' => l10n.storeMedical,
      _ => IndicTransliterator.transliterate(l10n.localeName, categoryKey),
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
      _ => IndicTransliterator.transliterate(l10n.localeName, rawCategory),
    };
  }

  static String expenseTitle(AppLocalizations l10n, String rawTitle) {
    return switch (rawTitle.trim().toLowerCase()) {
      'transport / tempo' => l10n.expTransportTempo,
      'chai & snacks' => l10n.expChaiSnacks,
      'carry bags' => l10n.expCarryBags,
      _ => IndicTransliterator.transliterate(l10n.localeName, rawTitle),
    };
  }

  /// Translates system-generated khata notes stored in canonical English.
  static String khataNote(
    AppLocalizations l10n,
    String? rawNote,
    String entryType,
  ) {
    final trimmed = rawNote?.trim() ?? '';
    final lang = l10n.localeName.split('_').first;
    final words = _khataTerms[lang] ?? _khataTerms['en']!;

    if (trimmed.isEmpty) {
      return switch (entryType.toLowerCase()) {
        'payment' => words['payment']!,
        'reversal' => words['reversal']!,
        _ => l10n.udhaar,
      };
    }

    final lower = trimmed.toLowerCase();
    if (lower == 'opening balance') return words['opening']!;
    if (lower.startsWith('bill ')) {
      return '${words['bill']!} ${trimmed.substring(5).trim()}';
    }
    if (lower.startsWith('reversal of ')) {
      return '${words['reversal_of']!} ${trimmed.substring(12).trim()}';
    }
    if (lower.startsWith('edited ')) {
      return '${words['edited']!} ${trimmed.substring(7).trim()}';
    }
    if (lower.startsWith('added by voice')) return words['voice_udhaar']!;
    if (lower.startsWith('payment by voice')) return words['voice_payment']!;
    return IndicTransliterator.transliterate(l10n.localeName, trimmed);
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

  static const Map<String, Map<String, String>> _khataTerms = {
    'en': {
      'opening': 'Opening balance',
      'bill': 'Bill',
      'reversal': 'Reversal',
      'reversal_of': 'Reversal of',
      'edited': 'Edited',
      'payment': 'Payment',
      'voice_udhaar': 'Added by voice',
      'voice_payment': 'Payment by voice',
    },
    'hi': {
      'opening': 'प्रारंभिक शेष',
      'bill': 'बिल',
      'reversal': 'वापसी',
      'reversal_of': 'बिल वापसी',
      'edited': 'संशोधित',
      'payment': 'भुगतान',
      'voice_udhaar': 'आवाज़ से उधार',
      'voice_payment': 'आवाज़ से भुगतान',
    },
    'gu': {
      'opening': 'શરૂઆતની બાકી',
      'bill': 'બિલ',
      'reversal': 'રદ / પરત',
      'reversal_of': 'બિલ પરત',
      'edited': 'સુધારેલ',
      'payment': 'ચૂકવણી',
      'voice_udhaar': 'અવાજથી ઉધાર',
      'voice_payment': 'અવાજથી ચૂકવણી',
    },
    'mr': {
      'opening': 'सुरुवातीची शिल्लक',
      'bill': 'बिल',
      'reversal': 'परत',
      'reversal_of': 'बिल परत',
      'edited': 'बदललेले',
      'payment': 'देयक',
      'voice_udhaar': 'आवाजाने उधार',
      'voice_payment': 'आवाजाने देयक',
    },
    'bn': {
      'opening': 'প্রারম্ভিক ব্যালেন্স',
      'bill': 'বিল',
      'reversal': 'বাতিল',
      'reversal_of': 'বিল বাতিল',
      'edited': 'সম্পাদিত',
      'payment': 'পেমেন্ট',
      'voice_udhaar': 'ভয়েসে বাকি',
      'voice_payment': 'ভয়েসে পেমেন্ট',
    },
    'ta': {
      'opening': 'தொடக்க நிலுவை',
      'bill': 'பில்',
      'reversal': 'ரத்து',
      'reversal_of': 'பில் ரத்து',
      'edited': 'திருத்தப்பட்டது',
      'payment': 'கட்டணம்',
      'voice_udhaar': 'குரல் கடன்',
      'voice_payment': 'குரல் கட்டணம்',
    },
    'te': {
      'opening': 'ప్రారంభ నిల్వ',
      'bill': 'బిల్',
      'reversal': 'రద్దు',
      'reversal_of': 'బిల్ రద్దు',
      'edited': 'సవరించబడింది',
      'payment': 'చెల్లింపు',
      'voice_udhaar': 'వాయిస్ అప్పు',
      'voice_payment': 'వాయిస్ చెల్లింపు',
    },
    'kn': {
      'opening': 'ಆರಂಭಿಕ ಬಾಕಿ',
      'bill': 'ಬಿಲ್',
      'reversal': 'ರದ್ದತಿ',
      'reversal_of': 'ಬಿಲ್ ರದ್ದತಿ',
      'edited': 'ತಿದ್ದುಪಡಿ',
      'payment': 'ಪಾವತಿ',
      'voice_udhaar': 'ಧ್ವನಿಯಿಂದ ಬಾಕಿ',
      'voice_payment': 'ಧ್ವನಿಯಿಂದ ಪಾವತಿ',
    },
    'ml': {
      'opening': 'തുടക്ക ബാക്കി',
      'bill': 'ബിൽ',
      'reversal': 'റദ്ദാക്കൽ',
      'reversal_of': 'ബിൽ റദ്ദാക്കൽ',
      'edited': 'തിരുത്തിയത്',
      'payment': 'പേയ്‌മെന്റ്',
      'voice_udhaar': 'ശബ്ദത്തിലൂടെ കടം',
      'voice_payment': 'ശബ്ദത്തിലൂടെ പേയ്‌മെന്റ്',
    },
    'pa': {
      'opening': 'ਸ਼ੁਰੂਆਤੀ ਬਕਾਇਆ',
      'bill': 'ਬਿੱਲ',
      'reversal': 'ਵਾਪਸੀ',
      'reversal_of': 'ਬਿੱਲ ਵਾਪਸੀ',
      'edited': 'ਸੋਧਿਆ',
      'payment': 'ਭੁਗਤਾਨ',
      'voice_udhaar': 'ਆਵਾਜ਼ ਰਾਹੀਂ ਉਧਾਰ',
      'voice_payment': 'ਆਵਾਜ਼ ਰਾਹੀਂ ਭੁਗਤਾਨ',
    },
    'or': {
      'opening': 'ପ୍ରାରମ୍ଭିକ ବାକି',
      'bill': 'ବିଲ୍',
      'reversal': 'ବାତିଲ୍',
      'reversal_of': 'ବିଲ୍ ବାତିଲ୍',
      'edited': 'ସଂଶୋଧିତ',
      'payment': 'ପେମେଣ୍ଟ',
      'voice_udhaar': 'ଭଏସ୍ ବାକି',
      'voice_payment': 'ଭଏସ୍ ପେମେଣ୍ଟ',
    },
    'as': {
      'opening': 'আৰম্ভণি বাকী',
      'bill': 'বিল',
      'reversal': 'বাতিল',
      'reversal_of': 'বিল বাতিল',
      'edited': 'সম্পাদিত',
      'payment': 'পৰিশোধ',
      'voice_udhaar': 'কণ্ঠত বাকী',
      'voice_payment': 'কণ্ঠত পৰিশোধ',
    },
    'ur': {
      'opening': 'ابتدائی بقایا',
      'bill': 'بل',
      'reversal': 'واپسی',
      'reversal_of': 'بل واپسی',
      'edited': 'ترمیم شدہ',
      'payment': 'ادائیگی',
      'voice_udhaar': 'آواز سے ادھار',
      'voice_payment': 'آواز سے ادائیگی',
    },
  };

  static const Map<String, Map<String, String>> _extraProducts = {
    'hi': {
      'notebook': 'नोटबुक',
      'ball pen': 'बॉल पेन',
      'pencil box': 'पेंसिल बॉक्स',
      'a4 paper': 'A4 पेपर',
      'glue stick': 'ग्लू स्टिक',
      'bandage roll': 'पट्टी रोल',
      'ors packet': 'ORS पैकेट',
      'cotton pack': 'रुई पैक',
      'soap bar': 'साबुन',
      'toothpaste': 'टूथपेस्ट',
      'detergent': 'डिटर्जेंट',
      'sabudana': 'साबूदाना',
      'rice': 'चावल',
      'chawal': 'चावल',
      'milk': 'दूध',
      'doodh': 'दूध',
      'salt': 'नमक',
      'namak': 'नमक',
      'tea': 'चाय पत्ती',
      'chai': 'चाय',
    },
    'gu': {
      'notebook': 'નોટબુક',
      'ball pen': 'બોલ પેન',
      'pencil box': 'પેન્સિલ બોક્સ',
      'a4 paper': 'A4 પેપર',
      'glue stick': 'ગ્લુ સ્ટિક',
      'bandage roll': 'પાટા રોલ',
      'ors packet': 'ORS પેકેટ',
      'cotton pack': 'રૂ પેક',
      'soap bar': 'સાબુ',
      'toothpaste': 'ટૂથપેસ્ટ',
      'detergent': 'ડિટર્જન્ટ',
      'sabudana': 'સાબુદાણા',
      'rice': 'ચોખા',
      'chawal': 'ચોખા',
      'milk': 'દૂધ',
      'doodh': 'દૂધ',
      'salt': 'મીઠું',
      'namak': 'મીઠું',
      'tea': 'ચા પત્તી',
      'chai': 'ચા',
    },
    'mr': {
      'notebook': 'वही',
      'ball pen': 'बॉल पेन',
      'pencil box': 'पेन्सिल बॉक्स',
      'a4 paper': 'A4 कागद',
      'glue stick': 'ग्लू स्टिक',
      'soap bar': 'साबण',
      'toothpaste': 'टूथपेस्ट',
      'detergent': 'डिटर्जंट',
      'sabudana': 'साबुदाणा',
      'rice': 'तांदूळ',
      'milk': 'दूध',
      'salt': 'मीठ',
    },
    'bn': {
      'notebook': 'খাতা',
      'ball pen': 'বল পেন',
      'soap bar': 'সাবান',
      'rice': 'চাল',
      'milk': 'দুধ',
      'salt': 'লবণ',
    },
    'ta': {
      'notebook': 'நோட்டுப் புத்தகம்',
      'ball pen': 'பால் பேனா',
      'soap bar': 'சோப்பு',
      'rice': 'அரிசி',
      'milk': 'பால்',
      'salt': 'உப்பு',
    },
    'te': {
      'notebook': 'నోట్‌బుక్',
      'ball pen': 'బాల్ పెన్',
      'soap bar': 'సబ్బు',
      'rice': 'బియ్యం',
      'milk': 'పాలు',
      'salt': 'ఉప్పు',
    },
    'kn': {
      'notebook': 'ನೋಟ್‌ಬುಕ್',
      'ball pen': 'ಬಾಲ್ ಪೆನ್',
      'soap bar': 'ಸಾಬೂನು',
      'rice': 'ಅಕ್ಕಿ',
      'milk': 'ಹಾಲು',
      'salt': 'ಉಪ್ಪು',
    },
    'ml': {
      'notebook': 'നോട്ട്ബുക്ക്',
      'ball pen': 'ബോൾ പേന',
      'soap bar': 'സോപ്പ്',
      'rice': 'അരി',
      'milk': 'പാൽ',
      'salt': 'ഉപ്പ്',
    },
    'pa': {
      'notebook': 'ਕਾਪੀ',
      'ball pen': 'ਬਾਲ ਪੈੱਨ',
      'soap bar': 'ਸਾਬਣ',
      'rice': 'ਚੌਲ',
      'milk': 'ਦੁੱਧ',
      'salt': 'ਲੂਣ',
    },
    'or': {
      'notebook': 'ଖାତା',
      'ball pen': 'ବଲ୍ ପେନ୍',
      'soap bar': 'ସାବୁନ',
      'rice': 'ଚାଉଳ',
      'milk': 'କ୍ଷୀର',
      'salt': 'ଲୁଣ',
    },
    'as': {
      'notebook': 'বহী',
      'ball pen': 'বল পেন',
      'soap bar': 'চাবোন',
      'rice': 'চাউল',
      'milk': 'গাখীৰ',
      'salt': 'নিমখ',
    },
    'ur': {
      'notebook': 'نوٹ بک',
      'ball pen': 'بال پین',
      'soap bar': 'صابن',
      'rice': 'چاول',
      'milk': 'دودھ',
      'salt': 'نمک',
    },
  };
}
