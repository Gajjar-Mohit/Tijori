/// Matches a written item name to a catalog product.
///
/// Deliberately strict: a wrong silent match corrupts stock, while a missed
/// match only asks the shopkeeper to pick once (and is then remembered).
library;

class MatchResult<T> {
  const MatchResult(this.item, this.score);

  final T item;

  /// `1.0` is an exact name or alias; lower values should be confirmed.
  final double score;

  bool get isExact => score >= 0.99;
}

final RegExp _sizeToken = RegExp(
  r'\b\d+(\.\d+)?\s*(kg|kgs|g|gm|gms|gram|grams|l|ltr|litre|liter|ml)\b',
);
final RegExp _zeroWidth = RegExp(r'[\u200B-\u200D\uFEFF]');
final RegExp _separators = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

String normalizeItemName(String text) => text
    .replaceAll(_zeroWidth, '')
    .toLowerCase()
    .replaceAll(_sizeToken, ' ')
    .replaceAll(_separators, ' ')
    .trim();

/// Common multilingual script variants for staple kirana items so scanned
/// Hindi/Gujarati parchis can suggest the right catalog product even before
/// the shopkeeper links a custom alias. Always scored below `1.0` so the
/// shopkeeper confirms once (after which it is saved as a product alias).
const Map<String, List<String>> _commonScriptAliases = {
  'toor dal': [
    'toor dal',
    'tuar dal',
    'tuvar dal',
    'tuver dal',
    'tur dal',
    'arhar dal',
    'तुवर दाल',
    'तुअर दाल',
    'तूर दाल',
    'તુવેર દાળ',
    'તુવેર',
  ],
  'moong dal': [
    'moong dal',
    'mung dal',
    'मूंग दाल',
    'मग दाल',
    'મગની દાળ',
    'મગ',
  ],
  'rice': ['rice', 'chawal', 'chokha', 'चावल', 'चोखा', 'ચોખા'],
  'aata': [
    'aata',
    'atta',
    'wheat flour',
    'आटा',
    'गेहूं का आटा',
    'ઘઉંનો લોટ',
    'લોટ',
  ],
  'cheeni': ['cheeni', 'chini', 'sugar', 'shakkar', 'चीनी', 'शक्कर', 'ખાંડ'],
  'jeera': ['jeera', 'jira', 'cumin', 'जीरा', 'જીરું'],
  'tel': [
    'tel',
    'oil',
    'cooking oil',
    'groundnut oil',
    'singtel',
    'sing tel',
    'सींगतेल',
    'सींग तेल',
    'मूंगफली तेल',
    'તેલ',
    'સીંગતેલ',
    'સીંગ તેલ',
  ],
  'salt': ['salt', 'namak', 'mithu', 'नमक', 'મીઠું'],
  'poha': ['poha', 'pohe', 'pauva', 'पोहा', 'पोहे', 'પૌવા', 'પૌંઆ'],
  'rava': ['rava', 'sooji', 'suji', 'रवा', 'सूजी', 'રવો', 'સોજી'],
  'ghee': ['ghee', 'desi ghee', 'घी', 'देसी घी', 'ઘી', 'દેશી ઘી'],
  'milk': ['milk', 'doodh', 'dudh', 'दूध', 'દૂધ'],
  'butter': ['butter', 'makkhan', 'मक्खन', 'માખણ'],
  'tea': ['tea', 'chai', 'chai patti', 'चाय', 'चाय पत्ती', 'ચા', 'ચા પત્તી'],
  'chili powder': [
    'chili powder',
    'chilli powder',
    'red chili',
    'red chilli',
    'chili',
    'chilli',
    'marchu',
    'marcha',
    'lal marchu',
    'lal marcha',
    'mirchi',
    'mirch',
    'lal mirch',
    'lal mirchi',
    'tikhalal',
    'મરચું',
    'લાલ મરચું',
    'મરચા',
    'मिर्च',
    'लाल मिर्च',
    'मिर्ची',
  ],
  'turmeric': [
    'turmeric',
    'turmeric powder',
    'haldi',
    'haldar',
    'halad',
    'हल्दी',
    'હળદર',
  ],
  'coriander': [
    'coriander',
    'coriander powder',
    'dhana',
    'dhaniya',
    'dhanajiru',
    'धनिया',
    'ધાણા',
    'ધાણાજીરું',
  ],
  'mustard': ['mustard', 'rai', 'mohri', 'sarson', 'सरसों', 'રાઈ'],
  'potato': ['potato', 'aloo', 'alu', 'bataka', 'batata', 'आलू', 'બટાકા'],
  'onion': ['onion', 'pyaaz', 'pyaj', 'kanda', 'dungli', 'प्याज', 'ડુંગળી'],
  'tomato': ['tomato', 'tamatar', 'tameta', 'टमाटर', 'ટમેટા'],
  'garlic': ['garlic', 'lahsun', 'lasan', 'लहसुन', 'લસણ'],
  'ginger': ['ginger', 'adrak', 'aadu', 'अदरक', 'આદુ'],
  'jaggery': ['jaggery', 'gud', 'gol', 'गुड़', 'ગોળ'],
  'besan': ['besan', 'gram flour', 'बेसन', 'બેસન'],
  'maida': ['maida', 'medo', 'refined flour', 'मैदा', 'મેંદો'],
  'curd': ['curd', 'yogurt', 'dahi', 'दही', 'દહીં'],
  'chana dal': ['chana dal', 'chana', 'चना दाल', 'ચણા દાળ'],
  'soap': ['soap', 'sabun', 'sabu', 'साबुन', 'સાબુ'],
  'biscuit': ['biscuit', 'biskut', 'बिस्किट', 'બિસ્કિટ'],
  'papad': ['papad', 'pappad', 'पापड़', 'પાપડ'],
  'sabudana': ['sabudana', 'sago', 'साबूदाना', 'સાબુદાણા'],
  'cashew': ['cashew', 'kaju', 'काजू', 'કાજુ'],
  'almond': ['almond', 'badam', 'बादाम', 'બદામ'],
  'raisins': ['raisins', 'kishmish', 'draksh', 'किशमिश', 'દ્રાક્ષ'],
  'asafoetida': ['asafoetida', 'hing', 'हींग', 'હીંગ'],
  'clove': ['clove', 'laung', 'lavang', 'लौंग', 'લવિંગ'],
  'cardamom': ['cardamom', 'elaichi', 'elchi', 'इलायची', 'એલચી'],
  'cinnamon': ['cinnamon', 'dalchini', 'taj', 'दालचीनी', 'તજ'],
  'black pepper': ['black pepper', 'kali mirch', 'mari', 'काली मिर्च', 'મરી'],
  'fenugreek': ['fenugreek', 'methi', 'मेथी', 'મેથી'],
  'fennel': ['fennel', 'saunf', 'variyali', 'सौंफ', 'વરિયાળી'],
  'carom seeds': ['carom seeds', 'ajwain', 'ajmo', 'अजवाइन', 'અજમો'],
  'agarbatti': ['agarbatti', 'incense', 'अगरबत्ती', 'અગરબત્તી'],
  'camphor': ['camphor', 'kapoor', 'karpoor', 'कपूर', 'કપૂર'],
};

/// Regional Indian-language spoken kirana names (Romanized and native script)
/// mapped to canonical English so DB records stay English regardless of the
/// language spoken by the shopkeeper.
const Map<String, String> _spokenPhraseToEnglish = {
  'lal marchu': 'chili powder',
  'lal marcha': 'chili powder',
  'lal mirch': 'chili powder',
  'lal mirchi': 'chili powder',
  'લીલું મરચું': 'green chili',
  'લાલ મરચું': 'chili powder',
  'लाल मिर्च': 'chili powder',
  'ghau no lot': 'wheat flour',
  'ghav no lot': 'wheat flour',
  'gehu ka aata': 'wheat flour',
  'sing tel': 'groundnut oil',
  'mungfali tel': 'groundnut oil',
  'kali mirch': 'black pepper',
  'desi ghee': 'ghee',
  'deshi ghee': 'ghee',
  'chai patti': 'tea',
  'chana dal': 'chana dal',
  'toor dal': 'toor dal',
  'tuvar dal': 'toor dal',
  'tuver dal': 'toor dal',
  'tuar dal': 'toor dal',
  'arhar dal': 'toor dal',
  'moong dal': 'moong dal',
  'મગની દાળ': 'moong dal',
  'તુવેર દાળ': 'toor dal',
  'ઘઉંનો લોટ': 'wheat flour',
  'સીંગ તેલ': 'groundnut oil',
  'દેશી ઘી': 'ghee',
  'ચા પત્તી': 'tea',
  'तुवर दाल': 'toor dal',
  'तुअर दाल': 'toor dal',
  'मूंग दाल': 'moong dal',
  'देसी घी': 'ghee',
  'सींग तेल': 'groundnut oil',
  'चाय पत्ती': 'tea',
  'गेहूं का आटा': 'wheat flour',
};

const Map<String, String> _spokenWordToEnglish = {
  'marchu': 'chili powder',
  'marcha': 'chili powder',
  'marchun': 'chili powder',
  'mirchi': 'chili powder',
  'mirch': 'chili powder',
  'મરચું': 'chili powder',
  'મરચા': 'chili powder',
  'मिर्च': 'chili powder',
  'मिर्ची': 'chili powder',
  'chokha': 'rice',
  'chawal': 'rice',
  'bhat': 'rice',
  'tandul': 'rice',
  'ચોખા': 'rice',
  'चावल': 'rice',
  'mithu': 'salt',
  'namak': 'salt',
  'meeth': 'salt',
  'lavan': 'salt',
  'મીઠું': 'salt',
  'नमक': 'salt',
  'khand': 'sugar',
  'shakkar': 'sugar',
  'sakhar': 'sugar',
  'chini': 'sugar',
  'ખાંડ': 'sugar',
  'चीनी': 'sugar',
  'शक्कर': 'sugar',
  'haldar': 'turmeric',
  'haldi': 'turmeric',
  'halad': 'turmeric',
  'હળદર': 'turmeric',
  'हल्दी': 'turmeric',
  'dhana': 'coriander',
  'dhaniya': 'coriander',
  'dhanajiru': 'coriander cumin powder',
  'ધાણા': 'coriander',
  'ધાણાજીરું': 'coriander cumin powder',
  'धनिया': 'coriander',
  'jeeru': 'cumin',
  'jira': 'cumin',
  'જીરું': 'cumin',
  'जीरा': 'cumin',
  'rai': 'mustard',
  'sarson': 'mustard',
  'mohri': 'mustard',
  'રાઈ': 'mustard',
  'सरसों': 'mustard',
  'singtel': 'groundnut oil',
  'સીંગતેલ': 'groundnut oil',
  'सींगतेल': 'groundnut oil',
  'tail': 'oil',
  'તેલ': 'oil',
  'तेल': 'oil',
  'lot': 'wheat flour',
  'atta': 'wheat flour',
  'લોટ': 'wheat flour',
  'आटा': 'wheat flour',
  'tuver': 'toor dal',
  'tuvar': 'toor dal',
  'tuar': 'toor dal',
  'arhar': 'toor dal',
  'તુવેર': 'toor dal',
  'तुवर': 'toor dal',
  'mag': 'moong dal',
  'મગ': 'moong dal',
  'मूंग': 'moong dal',
  'chana': 'chana dal',
  'ચણા': 'chana dal',
  'चना': 'chana dal',
  'pauva': 'poha',
  'pohe': 'poha',
  'પૌવા': 'poha',
  'પૌંઆ': 'poha',
  'पोहा': 'poha',
  'ravo': 'rava',
  'sooji': 'rava',
  'suji': 'rava',
  'રવો': 'rava',
  'સોજી': 'rava',
  'रवा': 'rava',
  'सूजी': 'rava',
  'tup': 'ghee',
  'tuup': 'ghee',
  'ઘી': 'ghee',
  'घी': 'ghee',
  'doodh': 'milk',
  'dudh': 'milk',
  'દૂધ': 'milk',
  'दूध': 'milk',
  'makkhan': 'butter',
  'માખણ': 'butter',
  'मक्खन': 'butter',
  'bataka': 'potato',
  'batata': 'potato',
  'aloo': 'potato',
  'alu': 'potato',
  'બટાકા': 'potato',
  'आलू': 'potato',
  'dungli': 'onion',
  'kanda': 'onion',
  'pyaaz': 'onion',
  'pyaj': 'onion',
  'ડુંગળી': 'onion',
  'प्याज': 'onion',
  'tameta': 'tomato',
  'tamatar': 'tomato',
  'ટમેટા': 'tomato',
  'टमाटर': 'tomato',
  'lasan': 'garlic',
  'lahsun': 'garlic',
  'લસણ': 'garlic',
  'लहसुन': 'garlic',
  'aadu': 'ginger',
  'adrak': 'ginger',
  'આદુ': 'ginger',
  'अदरक': 'ginger',
  'cha': 'tea',
  'chai': 'tea',
  'ચા': 'tea',
  'चाय': 'tea',
  'sabu': 'soap',
  'sabun': 'soap',
  'સાબુ': 'soap',
  'साबुन': 'soap',
  'dahi': 'curd',
  'દહીં': 'curd',
  'दही': 'curd',
  'medo': 'maida',
  'મેંદો': 'maida',
  'मैदा': 'maida',
  'બેસન': 'besan',
  'बेसन': 'besan',
  'gol': 'jaggery',
  'gud': 'jaggery',
  'ગોળ': 'jaggery',
  'गुड़': 'jaggery',
  'hing': 'asafoetida',
  'હીંગ': 'asafoetida',
  'हींग': 'asafoetida',
  'lavang': 'clove',
  'laung': 'clove',
  'લવિંગ': 'clove',
  'लौंग': 'clove',
  'elchi': 'cardamom',
  'elaichi': 'cardamom',
  'એલચી': 'cardamom',
  'इलायची': 'cardamom',
  'taj': 'cinnamon',
  'dalchini': 'cinnamon',
  'તજ': 'cinnamon',
  'दालचीनी': 'cinnamon',
  'mari': 'black pepper',
  'મરી': 'black pepper',
  'methi': 'fenugreek',
  'મેથી': 'fenugreek',
  'मेथी': 'fenugreek',
  'ajmo': 'carom seeds',
  'ajwain': 'carom seeds',
  'અજમો': 'carom seeds',
  'अजवाइन': 'carom seeds',
  'variyali': 'fennel',
  'saunf': 'fennel',
  'વરિયાળી': 'fennel',
  'सौंफ': 'fennel',
  'pappad': 'papad',
  'પાપડ': 'papad',
  'पापड़': 'papad',
  'kaju': 'cashew',
  'કાજુ': 'cashew',
  'काजू': 'cashew',
  'badam': 'almond',
  'બદામ': 'almond',
  'बादाम': 'almond',
  'draksh': 'raisins',
  'kishmish': 'raisins',
  'દ્રાક્ષ': 'raisins',
  'किशमिश': 'raisins',
  'સાબુદાણા': 'sabudana',
  'साबूदाना': 'sabudana',
  'biskut': 'biscuit',
  'બિસ્કિટ': 'biscuit',
  'बिस्किट': 'biscuit',
  'aggarbatti': 'agarbatti',
  'અગરબત્તી': 'agarbatti',
  'अगरबत्ती': 'agarbatti',
  'karpoor': 'camphor',
  'kapoor': 'camphor',
  'કપૂર': 'camphor',
  'कपूर': 'camphor',
};

/// Translates known Indian-language spoken kirana names into canonical English
/// so matching and newly created DB records stay in English.
/// Unrecognized names (e.g. brands like "Parle-G" or custom items) are kept intact.
String translateSpokenItemToEnglish(String raw) {
  final cleaned = normalizeItemName(raw);
  if (cleaned.isEmpty) return raw.trim();
  final phrase = _spokenPhraseToEnglish[cleaned];
  if (phrase != null) return phrase;
  final single = _spokenWordToEnglish[cleaned];
  if (single != null) return single;
  var out = cleaned;
  for (final entry in _spokenPhraseToEnglish.entries) {
    if (out.contains(entry.key)) {
      out = out.replaceAll(entry.key, entry.value);
    }
  }
  final words = out
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => _spokenWordToEnglish[w] ?? w)
      .join(' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return words.isEmpty ? raw.trim() : words;
}

/// Returns known Hindi/Gujarati/English script variants for a product whose
/// canonical name or aliases match a staple kirana group.
List<String> commonScriptAliasesFor(Iterable<String> productTerms) {
  final normalized = productTerms.map(normalizeItemName).toSet();
  final extra = <String>[];
  for (final entry in _commonScriptAliases.entries) {
    if (entry.value.any((v) => normalized.contains(normalizeItemName(v)))) {
      extra.addAll(entry.value);
    }
  }
  return extra;
}

double _score(String query, String term) {
  if (query == term) return 1;
  final q = query.split(' ').toSet();
  final t = term.split(' ').toSet();
  final shared = q.intersection(t).length;
  if (shared == 0) return 0;
  if (shared == q.length && shared == t.length) return 0.99;
  // "tata salt" contains all of "salt": likely, but must be confirmed.
  if (shared == t.length || shared == q.length) {
    return 0.6 + 0.3 * shared / (q.length > t.length ? q.length : t.length);
  }
  return shared / q.union(t).length;
}

/// Returns the single best match, or null when nothing is close or two
/// products are equally likely.
///
/// [secondaryTermsOf] supplies suggested multilingual synonyms that are capped
/// at `0.9` so they prompt confirmation rather than silently auto-matching.
MatchResult<T>? matchProduct<T>({
  required String query,
  required Iterable<T> items,
  required List<String> Function(T item) termsOf,
  List<String> Function(T item)? secondaryTermsOf,
  double threshold = 0.6,
}) {
  final q = normalizeItemName(query);
  if (q.isEmpty) return null;
  T? best;
  var bestScore = 0.0;
  var tied = false;
  for (final item in items) {
    var score = 0.0;
    for (final term in termsOf(item)) {
      final t = normalizeItemName(term);
      if (t.isEmpty) continue;
      final s = _score(q, t);
      if (s > score) score = s;
    }
    if (secondaryTermsOf != null) {
      for (final term in secondaryTermsOf(item)) {
        final t = normalizeItemName(term);
        if (t.isEmpty) continue;
        final raw = _score(q, t);
        final s = raw > 0.9 ? 0.9 : raw;
        if (s > score) score = s;
      }
    }
    if (score > bestScore) {
      best = item;
      bestScore = score;
      tied = false;
    } else if (score == bestScore && score > 0) {
      tied = true;
    }
  }
  if (best == null || tied || bestScore < threshold) return null;
  return MatchResult<T>(best, bestScore);
}
