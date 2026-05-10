import 'dart:math' as math;

import '../../data/models/note.dart';
import 'tokenizer.dart';

/// Term-frequency vector for a single string.
Map<String, double> _termFreq(String input) {
  final tokens = tokenize(input);
  if (tokens.isEmpty) return const {};
  final tf = <String, double>{};
  for (final t in tokens) {
    tf[t] = (tf[t] ?? 0) + 1;
  }
  // L2 normalise so longer notes don't dominate purely by length.
  double magSq = 0;
  for (final v in tf.values) {
    magSq += v * v;
  }
  if (magSq == 0) return tf;
  final mag = math.sqrt(magSq);
  return tf.map((k, v) => MapEntry(k, v / mag));
}

/// Cosine similarity in [0, 1] for the two pre-normalised TF vectors above.
double cosine(Map<String, double> a, Map<String, double> b) {
  if (a.isEmpty || b.isEmpty) return 0;
  // Walk the smaller map for cache friendliness.
  final small = a.length <= b.length ? a : b;
  final other = identical(small, a) ? b : a;
  double dot = 0;
  small.forEach((k, v) {
    final o = other[k];
    if (o != null) dot += v * o;
  });
  return dot;
}

class RelatedHit {
  RelatedHit(this.note, this.score);
  final Note note;
  final double score;
}

/// Top-N notes most similar to [text] from [pool]. Filtered by a small
/// threshold so unrelated thoughts don't get linked together by accident.
List<RelatedHit> findRelated(
  String text,
  Iterable<Note> pool, {
  int max = 3,
  double threshold = 0.18,
  String? excludeId,
}) {
  final v = _termFreq(text);
  if (v.isEmpty) return const [];

  final hits = <RelatedHit>[];
  for (final n in pool) {
    if (excludeId != null && n.id == excludeId) continue;
    final score = cosine(v, _termFreq(n.text));
    if (score >= threshold) hits.add(RelatedHit(n, score));
  }
  hits.sort((a, b) => b.score.compareTo(a.score));
  return hits.take(max).toList(growable: false);
}
