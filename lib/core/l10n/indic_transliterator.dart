/// Deterministic, zero-dependency, offline Latin → Indic script transliterator.
///
/// Display-only: database records stay in canonical English while any
/// user-entered shop name, customer name, product name, expense title, or note
/// renders in the selected Indian language's native script instantly (zero AI
/// or network requests).
library;

enum _Script {
  devanagari, // hi, mr
  gujarati, // gu
  bengali, // bn
  assamese, // as
  gurmukhi, // pa
  odia, // or
  tamil, // ta
  telugu, // te
  kannada, // kn
  malayalam, // ml
  urdu, // ur
}

abstract final class IndicTransliterator {
  /// Returns [text] rendered in the native script of [localeCode].
  ///
  /// - `'en'` returns [text] unchanged.
  /// - Already-native non-Latin tokens, numbers, currency amounts, bill codes
  ///   (e.g. `T-001`), and short uppercase acronyms (`UPI`, `GST`, `A4`, `ORS`)
  ///   are preserved verbatim.
  static String transliterate(String localeCode, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return text;
    final lang = localeCode.split('_').first.split('-').first.toLowerCase();
    final script = _scriptForLang(lang);
    if (script == null) return text;

    // Fast path: if text has no ASCII letters, return as-is.
    if (!RegExp(r'[a-zA-Z]').hasMatch(trimmed)) return text;

    // Split keeping whitespace and punctuation separators intact.
    final buf = StringBuffer();
    final tokenPattern = RegExp(r"[a-zA-Z]+|[^a-zA-Z]+");
    for (final match in tokenPattern.allMatches(text)) {
      final token = match.group(0)!;
      if (!RegExp(r'^[a-zA-Z]+$').hasMatch(token)) {
        buf.write(token);
        continue;
      }
      // Preserve short all-caps acronyms (UPI, GST, OTP, ORS, MRP, CSV, PDF, A4).
      if (_preservedAcronyms.contains(token.toUpperCase()) &&
          token == token.toUpperCase()) {
        buf.write(token);
        continue;
      }
      // Check adjacent digits like "A4" or "T-001" so bill codes stay intact.
      if (token.length == 1 && token == token.toUpperCase()) {
        final nextIdx = match.end;
        final prevIdx = match.start - 1;
        final nextChar = nextIdx < text.length ? text[nextIdx] : '';
        final prevChar = prevIdx >= 0 ? text[prevIdx] : '';
        if (nextChar == '-' ||
            RegExp(r'\d').hasMatch(nextChar) ||
            prevChar == '-') {
          buf.write(token);
          continue;
        }
      }
      buf.write(_transliterateWord(lang, script, token));
    }
    return buf.toString();
  }

  static _Script? _scriptForLang(String lang) => switch (lang) {
    'hi' || 'mr' => _Script.devanagari,
    'gu' => _Script.gujarati,
    'bn' => _Script.bengali,
    'as' => _Script.assamese,
    'pa' => _Script.gurmukhi,
    'or' => _Script.odia,
    'ta' => _Script.tamil,
    'te' => _Script.telugu,
    'kn' => _Script.kannada,
    'ml' => _Script.malayalam,
    'ur' => _Script.urdu,
    _ => null,
  };

  static const Set<String> _preservedAcronyms = {
    'UPI',
    'GST',
    'OTP',
    'ORS',
    'MRP',
    'CSV',
    'PDF',
    'JSON',
    'DOCX',
    'XLSX',
    'AI',
    'PIN',
    'ID',
    'SMS',
    'USB',
    'LED',
    'AC',
    'KG',
    'ML',
    'GM',
    'PC',
    'PCS',
  };

  static String _transliterateWord(String lang, _Script script, String word) {
    final lower = word.toLowerCase();
    // Exact lexical phonetic overrides for common English words in Indian
    // shop/product/customer names whose spelling isn't phonetic.
    final override = _wordOverride(lang, script, lower);
    if (override != null) return override;

    final phonetic = _englishSpellingFixes[lower] ?? lower;
    if (script == _Script.urdu) return _toUrdu(phonetic);
    return _toBrahmic(script, phonetic);
  }

  static String? _wordOverride(String lang, _Script script, String lower) {
    final langMap = _exactWordOverrides[lang];
    if (langMap != null && langMap.containsKey(lower)) return langMap[lower];
    // Share Devanagari common words between hi and mr if mr didn't override.
    if (lang == 'mr') {
      final hiHit = _exactWordOverrides['hi']?[lower];
      if (hiHit != null) return hiHit;
    }
    return null;
  }

  /// Respells common silent-letter / irregular English words found in Indian
  /// store & product names into clean phonetic Roman before Indic conversion.
  static const Map<String, String> _englishSpellingFixes = {
    'store': 'stor',
    'stores': 'stors',
    'general': 'jenral',
    'medical': 'medikal',
    'stationery': 'steshnari',
    'stationary': 'steshnari',
    'super': 'supar',
    'market': 'market',
    'mart': 'mart',
    'shop': 'shop',
    'traders': 'tredars',
    'enterprise': 'entarpraiz',
    'enterprises': 'entarpraizes',
    'brothers': 'bradars',
    'brother': 'bradar',
    'sons': 'sans',
    'sales': 'sels',
    'agency': 'ejensi',
    'provision': 'provijan',
    'provisions': 'provijans',
    'bazaar': 'bajar',
    'bazar': 'bajar',
    'center': 'sentar',
    'centre': 'sentar',
    'corner': 'kornar',
    'point': 'point',
    'hub': 'hab',
    'plus': 'plas',
    'new': 'nyu',
    'fresh': 'fresh',
    'pure': 'pyor',
    'gold': 'gold',
    'silver': 'silvar',
    'royal': 'royal',
    'classic': 'klasik',
    'original': 'orijinal',
    'easy': 'izi',
    'wash': 'wosh',
    'soap': 'sop',
    'bathing': 'bething',
    'shampoo': 'shampu',
    'toothpaste': 'tuthpest',
    'toothbrush': 'tuthbrash',
    'brush': 'brash',
    'powder': 'paudar',
    'butter': 'batar',
    'cheese': 'chiz',
    'milk': 'milk',
    'cream': 'krim',
    'curd': 'kard',
    'salt': 'solt',
    'sugar': 'shugar',
    'oil': 'oil',
    'sunflower': 'sanflawar',
    'sunlight': 'sanlait',
    'groundnut': 'graundnat',
    'mustard': 'mastard',
    'coconut': 'kokonat',
    'fortune': 'forchun',
    'rice': 'rais',
    'wheat': 'whit',
    'flour': 'flawar',
    'chili': 'chili',
    'chilli': 'chili',
    'pepper': 'pepar',
    'turmeric': 'tarmarik',
    'coriander': 'koriendar',
    'cumin': 'kyumin',
    'spice': 'spais',
    'spices': 'spaises',
    'tea': 'ti',
    'leaf': 'lif',
    'coffee': 'kofi',
    'premium': 'primiyam',
    'chips': 'chips',
    'salted': 'solted',
    'biscuit': 'biskit',
    'biscuits': 'biskits',
    'cookie': 'kuki',
    'cookies': 'kukis',
    'chocolate': 'choklet',
    'noodles': 'nudals',
    'sauce': 'sos',
    'jam': 'jam',
    'honey': 'hani',
    'juice': 'jus',
    'water': 'wotar',
    'cold': 'kold',
    'drink': 'drink',
    'bottle': 'botal',
    'pack': 'pak',
    'packet': 'paket',
    'box': 'boks',
    'bag': 'bag',
    'roll': 'rol',
    'refill': 'rifil',
    'flash': 'flash',
    'knight': 'nait',
    'good': 'gud',
    'long': 'long',
    'short': 'short',
    'white': 'whait',
    'black': 'blak',
    'red': 'red',
    'green': 'grin',
    'blue': 'blu',
    'yellow': 'yelo',
    'detergent': 'ditarjent',
    'liquid': 'likwid',
    'vacuum': 'vakyum',
    'evaporated': 'ivaporeted',
    'pasteurised': 'pachuraizd',
    'pasteurized': 'pachuraizd',
    'refined': 'rifaind',
    'organic': 'organik',
    'natural': 'nechural',
    'cow': 'kau',
    'buffalo': 'bafelo',
    'notebook': 'notbuk',
    'book': 'buk',
    'books': 'buks',
    'paper': 'pepar',
    'pen': 'pen',
    'pencil': 'pensil',
    'glue': 'glu',
    'stick': 'stik',
    'eraser': 'irezar',
    'scale': 'skel',
    'bandage': 'bandej',
    'cotton': 'kotan',
    'syrup': 'sirap',
    'tablet': 'tablet',
    'bill': 'bil',
    'voice': 'vois',
    'entry': 'entri',
    'balance': 'balens',
    'opening': 'opening',
    'expense': 'ekspens',
    'delivery': 'dilivari',
    'transport': 'transpor',
    'tempo': 'tempo',
    'snacks': 'snaks',
    'carry': 'keri',
    'bags': 'bags',
    'light': 'lait',
    'electricity': 'ilektrisiti',
    'rent': 'rent',
    'salary': 'selari',
    'mahavir': 'mahavir',
    'shree': 'shri',
    'ganesh': 'ganesh',
    'krishna': 'krishna',
    'sureshbhai': 'sureshbhai',
    'rameshbhai': 'rameshbhai',
    'maheshbhai': 'maheshbhai',
    'patel': 'patel',
    'shah': 'shah',
    'sharma': 'sharma',
    'gupta': 'gupta',
    'verma': 'varma',
    'singh': 'singh',
    'kumar': 'kumar',
    'mehta': 'mehta',
    'desai': 'desai',
    'joshi': 'joshi',
    'everest': 'evarest',
    'aashirvaad': 'ashirvad',
    'aashirwad': 'ashirvad',
    'shuddha': 'shuddh',
    'chakki': 'chakki',
    'amul': 'amul',
    'tata': 'tata',
    'parle': 'parle',
    'maggi': 'magi',
    'dettol': 'detol',
    'surf': 'sarf',
    'excel': 'eksel',
    'lays': 'lez',
    'lay': 'le',
    'sampann': 'sampann',
    'wagh': 'wagh',
    'bakri': 'bakri',
    'tikhalal': 'tikhalal',
    'tikhlaal': 'tikhalal',
    'sugarfree': 'shugarfri',
    'colgate': 'kolget',
    'lifebuoy': 'laifboi',
    'lux': 'laks',
    'dove': 'dav',
    'clinic': 'klinik',
    'pepsodent': 'pepsodent',
    'britannia': 'britaniya',
    'sunfeast': 'sanfist',
    'haldiram': 'haldiram',
    'bikaji': 'bikaji',
    'mdh': 'mdh',
  };

  /// Curated native renderings for ultra-common words where script spelling
  /// conventions are well-known.
  static const Map<String, Map<String, String>> _exactWordOverrides = {
    'hi': {
      'store': 'स्टोर',
      'stores': 'स्टोर्स',
      'kirana': 'किराना',
      'general': 'जनरल',
      'medical': 'मेडिकल',
      'stationery': 'स्टेशनरी',
      'mart': 'मार्ट',
      'shop': 'शॉप',
      'mahavir': 'महावीर',
      'patel': 'पटेल',
      'bhai': 'भाई',
      'sureshbhai': 'सुरेशभाई',
      'rameshbhai': 'रमेशभाई',
      'shree': 'श्री',
      'ganesh': 'गणेश',
      'salt': 'नमक',
      'sugar': 'चीनी',
      'oil': 'तेल',
      'rice': 'चावल',
      'milk': 'दूध',
      'butter': 'मक्खन',
      'ghee': 'घी',
      'soap': 'साबुन',
      'chili': 'मिर्च',
      'powder': 'पाउडर',
      'tata': 'टाटा',
      'amul': 'अमूल',
      'everest': 'एवरेस्ट',
      'fortune': 'फॉर्च्यून',
      'dettol': 'डेटॉल',
      'maggi': 'मैगी',
      'surf': 'सर्फ',
      'excel': 'एक्सेल',
      'parle': 'पार्ले',
      'tea': 'चाय',
    },
    'gu': {
      'store': 'સ્ટોર',
      'stores': 'સ્ટોર્સ',
      'kirana': 'કિરાણા',
      'general': 'જનરલ',
      'medical': 'મેડિકલ',
      'stationery': 'સ્ટેશનરી',
      'mart': 'માર્ટ',
      'shop': 'શોપ',
      'mahavir': 'મહાવીર',
      'patel': 'પટેલ',
      'bhai': 'ભાઈ',
      'sureshbhai': 'સુરેશભાઈ',
      'rameshbhai': 'રમેશભાઈ',
      'shree': 'શ્રી',
      'ganesh': 'ગણેશ',
      'salt': 'મીઠું',
      'sugar': 'ખાંડ',
      'oil': 'તેલ',
      'rice': 'ચોખા',
      'milk': 'દૂધ',
      'butter': 'માખણ',
      'ghee': 'ઘી',
      'soap': 'સાબુ',
      'chili': 'મરચું',
      'powder': 'પાવડર',
      'tata': 'ટાટા',
      'amul': 'અમૂલ',
      'everest': 'એવરેસ્ટ',
      'fortune': 'ફોર્ચ્યુન',
      'dettol': 'ડેટોલ',
      'maggi': 'મેગી',
      'surf': 'સર્ફ',
      'excel': 'એક્સેલ',
      'parle': 'પાર્લે',
      'tea': 'ચા',
    },
    'or': {
      'store': 'ଷ୍ଟୋର',
      'stores': 'ଷ୍ଟୋର',
      'kirana': 'କିରାଣା',
      'general': 'ଜେନେରାଲ',
      'medical': 'ମେଡିକାଲ',
      'stationery': 'ଷ୍ଟେସନାରୀ',
      'mart': 'ମାର୍ଟ',
      'shop': 'ସପ୍',
      'mahavir': 'ମହାବୀର',
      'patel': 'ପଟେଲ',
      'bhai': 'ଭାଇ',
      'sureshbhai': 'ସୁରେଶଭାଇ',
      'rameshbhai': 'ରମେଶଭାଇ',
      'shree': 'ଶ୍ରୀ',
      'ganesh': 'ଗଣେଶ',
      'salt': 'ଲୁଣ',
      'sugar': 'ଚିନି',
      'oil': 'ତେଲ',
      'rice': 'ଚାଉଳ',
      'milk': 'କ୍ଷୀର',
      'butter': 'ଲହୁଣୀ',
      'ghee': 'ଘିଅ',
      'soap': 'ସାବୁନ',
      'chili': 'ଲଙ୍କା',
      'powder': 'ଗୁଣ୍ଡ',
      'tata': 'ଟାଟା',
      'amul': 'ଅମୂଲ',
      'everest': 'ଏଭରେଷ୍ଟ',
      'fortune': 'ଫରଚ୍ୟୁନ୍',
      'dettol': 'ଡେଟୋଲ୍',
      'maggi': 'ମ୍ୟାଗି',
      'surf': 'ସର୍ଫ',
      'excel': 'ଏକ୍ସେଲ୍',
      'parle': 'ପାର୍ଲେ',
      'tea': 'ଚା',
    },
    'bn': {
      'store': 'স্টোর',
      'stores': 'স্টোর্স',
      'kirana': 'মুদি',
      'general': 'জেনারেল',
      'medical': 'মেডিকেল',
      'stationery': 'স্টেশনারি',
      'mahavir': 'মহাবীর',
      'patel': 'প্যাটেল',
      'bhai': 'ভাই',
      'sureshbhai': 'সুরেশভাই',
      'shree': 'শ্রী',
      'ganesh': 'গণেশ',
      'salt': 'লবণ',
      'sugar': 'চিনি',
      'oil': 'তেল',
      'rice': 'চাল',
      'milk': 'দুধ',
      'ghee': 'ঘি',
      'soap': 'সাবান',
      'tea': 'চা',
    },
    'as': {
      'store': 'ষ্ট’ৰ',
      'stores': 'ষ্ট’ৰছ',
      'kirana': 'কীৰানা',
      'general': 'জেনেৰেল',
      'medical': 'মেডিকেল',
      'stationery': 'ষ্টেচনাৰী',
      'mahavir': 'মহাবীৰ',
      'patel': 'পেটেল',
      'bhai': 'ভাই',
      'sureshbhai': 'সুৰেশভাই',
      'shree': 'শ্ৰী',
      'ganesh': 'গণেশ',
      'salt': 'নিমখ',
      'sugar': 'চেনি',
      'oil': 'তেল',
      'rice': 'চাউল',
      'milk': 'গাখীৰ',
      'ghee': 'ঘিউ',
      'soap': 'চাবোন',
      'tea': 'চাহ',
    },
    'ta': {
      'store': 'ஸ்டோர்',
      'stores': 'ஸ்டோர்ஸ்',
      'kirana': 'மளிகை',
      'general': 'ஜெனரல்',
      'medical': 'மெடிக்கல்',
      'stationery': 'ஸ்டேஷனரி',
      'mahavir': 'மஹாவீர்',
      'patel': 'படேல்',
      'bhai': 'பாய்',
      'sureshbhai': 'சுரேஷ்பாய்',
      'shree': 'ஸ்ரீ',
      'ganesh': 'கணேஷ்',
      'salt': 'உப்பு',
      'sugar': 'சர்க்கரை',
      'oil': 'எண்ணெய்',
      'rice': 'அரிசி',
      'milk': 'பால்',
      'ghee': 'நெய்',
      'soap': 'சோப்பு',
      'tea': 'டீ',
    },
    'te': {
      'store': 'స్టోర్',
      'stores': 'స్టోర్స్',
      'kirana': 'కిరాణా',
      'general': 'జనరల్',
      'medical': 'మెడికల్',
      'stationery': 'స్టేషనరీ',
      'mahavir': 'మహావీర్',
      'patel': 'పటేల్',
      'bhai': 'భాయ్',
      'sureshbhai': 'సురేష్‌భాయ్',
      'shree': 'శ్రీ',
      'ganesh': 'గణేష్',
      'salt': 'ఉప్పు',
      'sugar': 'చక్కెర',
      'oil': 'నూనె',
      'rice': 'బియ్యం',
      'milk': 'పాలు',
      'ghee': 'నెయ్యి',
      'soap': 'సబ్బు',
      'tea': 'టీ',
    },
    'kn': {
      'store': 'ಸ್ಟೋರ್',
      'stores': 'ಸ್ಟೋರ್ಸ್',
      'kirana': 'ಕಿರಾಣಿ',
      'general': 'ಜನರಲ್',
      'medical': 'ಮೆಡಿಕಲ್',
      'stationery': 'ಸ್ಟೇಷನರಿ',
      'mahavir': 'ಮಹಾವೀರ್',
      'patel': 'ಪಟೇಲ್',
      'bhai': 'ಭಾಯ್',
      'sureshbhai': 'ಸುರೇಶ್‌ಭಾಯ್',
      'shree': 'ಶ್ರೀ',
      'ganesh': 'ಗಣೇಶ್',
      'salt': 'ಉಪ್ಪು',
      'sugar': 'ಸಕ್ಕರೆ',
      'oil': 'ಎಣ್ಣೆ',
      'rice': 'ಅಕ್ಕಿ',
      'milk': 'ಹಾಲು',
      'ghee': 'ತುಪ್ಪ',
      'soap': 'ಸಾಬೂನು',
      'tea': 'ಚಹಾ',
    },
    'ml': {
      'store': 'സ്റ്റോർ',
      'stores': 'സ്റ്റോർസ്',
      'kirana': 'പലചരക്ക്',
      'general': 'ജനറൽ',
      'medical': 'മെഡിക്കൽ',
      'stationery': 'സ്റ്റേഷനറി',
      'mahavir': 'മഹാവീർ',
      'patel': 'പട്ടേൽ',
      'bhai': 'ഭായ്',
      'sureshbhai': 'സുരേഷ്ഭായ്',
      'shree': 'ശ്രീ',
      'ganesh': 'ഗണേഷ്',
      'salt': 'ഉപ്പ്',
      'sugar': 'പഞ്ചസാര',
      'oil': 'എണ്ണ',
      'rice': 'അരി',
      'milk': 'പാൽ',
      'ghee': 'നെയ്യ്',
      'soap': 'സോപ്പ്',
      'tea': 'ചായ',
    },
    'pa': {
      'store': 'ਸਟੋਰ',
      'stores': 'ਸਟੋਰਸ',
      'kirana': 'ਕਿਰਾਨਾ',
      'general': 'ਜਨਰਲ',
      'medical': 'ਮੈਡੀਕਲ',
      'stationery': 'ਸਟੇਸ਼ਨਰੀ',
      'mahavir': 'ਮਹਾਵੀਰ',
      'patel': 'ਪਟੇਲ',
      'bhai': 'ਭਾਈ',
      'sureshbhai': 'ਸੁਰੇਸ਼ਭਾਈ',
      'shree': 'ਸ਼੍ਰੀ',
      'ganesh': 'ਗਣੇਸ਼',
      'salt': 'ਲੂਣ',
      'sugar': 'ਖੰਡ',
      'oil': 'ਤੇਲ',
      'rice': 'ਚੌਲ',
      'milk': 'ਦੁੱਧ',
      'ghee': 'ਘਿਓ',
      'soap': 'ਸਾਬਣ',
      'tea': 'ਚਾਹ',
    },
    'ur': {
      'store': 'اسٹور',
      'stores': 'اسٹورز',
      'kirana': 'کرانہ',
      'general': 'جنرل',
      'medical': 'میڈیکل',
      'stationery': 'اسٹیشنری',
      'mahavir': 'مہاویر',
      'patel': 'پٹیل',
      'bhai': 'بھائی',
      'sureshbhai': 'سریش بھائی',
      'shree': 'شری',
      'ganesh': 'گنیش',
      'salt': 'نمک',
      'sugar': 'چینی',
      'oil': 'تیل',
      'rice': 'چاول',
      'milk': 'دودھ',
      'ghee': 'گھی',
      'soap': 'صابن',
      'tea': 'چائے',
    },
  };

  // --- Brahmic phonetic transliteration engine ---

  static String _toBrahmic(_Script script, String input) {
    final t = _tables[script]!;
    final out = StringBuffer();
    var i = 0;
    final len = input.length;
    var afterConsonant = false;

    while (i < len) {
      // Match consonant digraphs first, then single consonant.
      final cons = _matchLongest(input, i, _consonantOrder);
      if (cons != null) {
        if (afterConsonant) {
          // Insert virama between consecutive consonants (e.g. "st" -> "स्ट").
          out.write(t.virama);
        }
        out.write(t.cons[cons]!);
        i += cons.length;
        afterConsonant = true;
        continue;
      }

      // Match vowel digraphs first, then single vowel.
      final vow = _matchLongest(input, i, _vowelOrder);
      if (vow != null) {
        if (afterConsonant) {
          // "a" is the inherent vowel in Brahmic abugidas.
          final matra = t.matra[vow] ?? '';
          if (vow != 'a') {
            out.write(matra);
          }
        } else {
          out.write(t.vowel[vow] ?? '');
        }
        i += vow.length;
        afterConsonant = false;
        continue;
      }

      // Unknown character (rare).
      if (afterConsonant) {
        out.write(t.virama);
        afterConsonant = false;
      }
      out.write(input[i]);
      i++;
    }

    // Word-final consonant: keep inherent 'a' omitted in scripts that use
    // schwa-deletion visually (Tamil/Malayalam/Kannada/Telugu generally keep
    // virama/pulli only where appropriate; for clean readability, omit final
    // virama in hi/gu/mr/bn/as/or/pa just like natural Indian signage).
    return out.toString();
  }

  static String _toUrdu(String input) {
    final out = StringBuffer();
    var i = 0;
    while (i < input.length) {
      final token = _matchLongest(input, i, _urduOrder);
      if (token != null) {
        out.write(_urduMap[token]!);
        i += token.length;
      } else {
        out.write(input[i]);
        i++;
      }
    }
    return out.toString();
  }

  static String? _matchLongest(String s, int index, List<String> keys) {
    for (final k in keys) {
      if (index + k.length <= s.length &&
          s.substring(index, index + k.length) == k) {
        return k;
      }
    }
    return null;
  }

  static const List<String> _consonantOrder = [
    'chh',
    'ksh',
    'gya',
    'kh',
    'gh',
    'ch',
    'jh',
    'th',
    'dh',
    'ph',
    'bh',
    'sh',
    'zh',
    'ng',
    'ny',
    'k',
    'g',
    'c',
    'j',
    't',
    'd',
    'n',
    'p',
    'f',
    'b',
    'm',
    'y',
    'r',
    'l',
    'v',
    'w',
    's',
    'z',
    'h',
    'q',
    'x',
  ];

  static const List<String> _vowelOrder = [
    'aa',
    'ee',
    'ii',
    'oo',
    'uu',
    'ai',
    'au',
    'ei',
    'ou',
    'a',
    'e',
    'i',
    'o',
    'u',
  ];

  static const List<String> _urduOrder = [
    'chh',
    'kh',
    'gh',
    'ch',
    'jh',
    'th',
    'dh',
    'ph',
    'bh',
    'sh',
    'aa',
    'ee',
    'oo',
    'ai',
    'au',
    'a',
    'e',
    'i',
    'o',
    'u',
    'k',
    'g',
    'c',
    'j',
    't',
    'd',
    'n',
    'p',
    'f',
    'b',
    'm',
    'y',
    'r',
    'l',
    'v',
    'w',
    's',
    'z',
    'h',
    'q',
    'x',
  ];

  static const Map<String, String> _urduMap = {
    'chh': 'چھ',
    'kh': 'خ',
    'gh': 'گھ',
    'ch': 'چ',
    'jh': 'جھ',
    'th': 'تھ',
    'dh': 'دھ',
    'ph': 'پھ',
    'bh': 'بھ',
    'sh': 'ش',
    'aa': 'ا',
    'ee': 'ی',
    'oo': 'و',
    'ai': 'ے',
    'au': 'و',
    'a': '',
    'e': 'ے',
    'i': 'ی',
    'o': 'و',
    'u': 'و',
    'k': 'ک',
    'g': 'گ',
    'c': 'ک',
    'j': 'ج',
    't': 'ت',
    'd': 'د',
    'n': 'ن',
    'p': 'پ',
    'f': 'ف',
    'b': 'ب',
    'm': 'م',
    'y': 'ی',
    'r': 'ر',
    'l': 'ل',
    'v': 'و',
    'w': 'و',
    's': 'س',
    'z': 'ز',
    'h': 'ہ',
    'q': 'ق',
    'x': 'کس',
  };

  /// Offset-based generator for Brahmic Unicode blocks (all share identical
  /// ISO-15919 code point positions!).
  static _ScriptTable _brahmic(int base, {String? ra, String? va}) {
    String ch(int offset) => String.fromCharCode(base + offset);
    final rChar = ra ?? ch(0x30);
    final vChar = va ?? ch(0x35);
    return _ScriptTable(
      virama: ch(0x4D),
      vowel: {
        'a': ch(0x05),
        'aa': ch(0x06),
        'i': ch(0x07),
        'ii': ch(0x08),
        'ee': ch(0x08),
        'u': ch(0x09),
        'uu': ch(0x0A),
        'oo': ch(0x0A),
        'e': ch(0x0F),
        'ei': ch(0x0F),
        'ai': ch(0x10),
        'o': ch(0x13),
        'ou': ch(0x14),
        'au': ch(0x14),
      },
      matra: {
        'a': '',
        'aa': ch(0x3E),
        'i': ch(0x3F),
        'ii': ch(0x40),
        'ee': ch(0x40),
        'u': ch(0x41),
        'uu': ch(0x42),
        'oo': ch(0x42),
        'e': ch(0x47),
        'ei': ch(0x47),
        'ai': ch(0x48),
        'o': ch(0x4B),
        'ou': ch(0x4C),
        'au': ch(0x4C),
      },
      cons: {
        'k': ch(0x15),
        'q': ch(0x15),
        'c': ch(0x15),
        'kh': ch(0x16),
        'g': ch(0x17),
        'gh': ch(0x18),
        'ng': ch(0x19),
        'ch': ch(0x1A),
        'chh': ch(0x1B),
        'j': ch(0x1C),
        'z': ch(0x1C),
        'jh': ch(0x1D),
        'ny': ch(0x1E),
        't': ch(0x24),
        'th': ch(0x25),
        'd': ch(0x26),
        'dh': ch(0x27),
        'n': ch(0x28),
        'p': ch(0x2A),
        'ph': ch(0x2B),
        'f': ch(0x2B),
        'b': ch(0x2C),
        'bh': ch(0x2D),
        'm': ch(0x2E),
        'y': ch(0x2F),
        'r': rChar,
        'l': ch(0x32),
        'v': vChar,
        'w': vChar,
        'sh': ch(0x36),
        'zh': ch(0x36),
        's': ch(0x38),
        'h': ch(0x39),
        'x': '${ch(0x15)}${ch(0x4D)}${ch(0x38)}',
        'ksh': '${ch(0x15)}${ch(0x4D)}${ch(0x37)}',
        'gya': '${ch(0x1C)}${ch(0x4D)}${ch(0x1E)}',
      },
    );
  }

  static final Map<_Script, _ScriptTable> _tables = {
    _Script.devanagari: _brahmic(0x0900),
    _Script.bengali: _brahmic(0x0980, va: '\u09AC'),
    _Script.assamese: _brahmic(0x0980, ra: '\u09F0', va: '\u09F1'),
    _Script.gurmukhi: _brahmic(0x0A00),
    _Script.gujarati: _brahmic(0x0A80),
    _Script.odia: _brahmic(0x0B00),
    _Script.tamil: _tamilTable(),
    _Script.telugu: _brahmic(0x0C00),
    _Script.kannada: _brahmic(0x0C80),
    _Script.malayalam: _brahmic(0x0D00),
  };

  /// Tamil omits aspirated & voiced stop slots, so map them to its native letters.
  static _ScriptTable _tamilTable() {
    return _ScriptTable(
      virama: '்',
      vowel: {
        'a': 'அ',
        'aa': 'ஆ',
        'i': 'இ',
        'ii': 'ஈ',
        'ee': 'ஈ',
        'u': 'உ',
        'uu': 'ஊ',
        'oo': 'ஊ',
        'e': 'எ',
        'ei': 'ஏ',
        'ai': 'ஐ',
        'o': 'ஒ',
        'ou': 'ஔ',
        'au': 'ஔ',
      },
      matra: {
        'a': '',
        'aa': 'ா',
        'i': 'ி',
        'ii': 'ீ',
        'ee': 'ீ',
        'u': 'ு',
        'uu': 'ூ',
        'oo': 'ூ',
        'e': 'ெ',
        'ei': 'ே',
        'ai': 'ை',
        'o': 'ொ',
        'ou': 'ௌ',
        'au': 'ௌ',
      },
      cons: {
        'k': 'க',
        'kh': 'க',
        'g': 'க',
        'gh': 'க',
        'q': 'க',
        'c': 'க',
        'ng': 'ங',
        'ch': 'ச',
        'chh': 'ச',
        'j': 'ஜ',
        'jh': 'ஜ',
        'z': 'ஜ',
        'ny': 'ஞ',
        't': 'த',
        'th': 'த',
        'd': 'த',
        'dh': 'த',
        'n': 'ந',
        'p': 'ப',
        'ph': 'ப',
        'f': 'ப',
        'b': 'ப',
        'bh': 'ப',
        'm': 'ம',
        'y': 'ய',
        'r': 'ர',
        'l': 'ல',
        'v': 'வ',
        'w': 'வ',
        'sh': 'ஷ',
        'zh': 'ழ',
        's': 'ஸ',
        'h': 'ஹ',
        'x': 'க்ஸ',
        'ksh': 'க்ஷ',
        'gya': 'ஞ',
      },
    );
  }
}

class _ScriptTable {
  const _ScriptTable({
    required this.virama,
    required this.vowel,
    required this.matra,
    required this.cons,
  });

  final String virama;
  final Map<String, String> vowel;
  final Map<String, String> matra;
  final Map<String, String> cons;
}
