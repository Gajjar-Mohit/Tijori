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
final RegExp _separators = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

String normalizeItemName(String text) => text
    .toLowerCase()
    .replaceAll(_sizeToken, ' ')
    .replaceAll(_separators, ' ')
    .trim();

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
MatchResult<T>? matchProduct<T>({
  required String query,
  required Iterable<T> items,
  required List<String> Function(T item) termsOf,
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
