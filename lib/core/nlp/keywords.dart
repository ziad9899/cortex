import '../../data/models/note.dart';
import 'tokenizer.dart';

class KeywordCount {
  KeywordCount(this.word, this.count);
  final String word;
  final int count;
}

/// Top recurring tokens across a window of notes. Filters singletons so the
/// summary view shows things that actually came back.
List<KeywordCount> extractTopKeywords(
  Iterable<Note> notes, {
  int max = 6,
  int minLength = 4,
  int minCount = 2,
}) {
  final freq = <String, int>{};
  for (final n in notes) {
    for (final tok in tokenize(n.text)) {
      if (tok.length < minLength) continue;
      freq[tok] = (freq[tok] ?? 0) + 1;
    }
  }
  final entries = freq.entries
      .where((e) => e.value >= minCount)
      .toList(growable: false)
    ..sort((a, b) => b.value.compareTo(a.value));
  return entries.take(max).map((e) => KeywordCount(e.key, e.value)).toList();
}
