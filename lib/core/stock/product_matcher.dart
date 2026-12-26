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
};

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
