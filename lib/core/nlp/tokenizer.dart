import 'stopwords.dart';

/// Splits a string into meaningful tokens — drops punctuation, normalises
/// Arabic letters that differ only by hamza/alif form, drops stopwords and
/// anything shorter than 3 chars.
List<String> tokenize(String input) {
  final lowered = input.toLowerCase();

  // Keep Arabic letters (U+0600–U+06FF) and Latin a–z; everything else becomes space.
  final cleaned = lowered.replaceAll(
    RegExp(r'[^؀-ۿa-z]+'),
    ' ',
  );

  final out = <String>[];
  for (final raw in cleaned.split(RegExp(r'\s+'))) {
    if (raw.isEmpty) continue;
    final t = _normaliseArabic(raw);
    if (t.length < 3) continue;
    if (arabicStopwords.contains(t)) continue;
    if (englishStopwords.contains(t)) continue;
    out.add(t);
  }
  return out;
}

/// Light Arabic normalisation: collapse alif variants, drop tatweel + diacritics,
/// unify yaa/alif maqsura, and ta marbuta → ha so common variants match.
String normaliseArabic(String s) {
  return s
      .replaceAll(RegExp('[ً-ْ]'), '') // diacritics
      .replaceAll('ـ', '') // tatweel
      .replaceAll(RegExp('[آأإ]'), 'ا') // alif variants
      .replaceAll('ى', 'ي') // alif maqsura → yaa
      .replaceAll('ة', 'ه'); // ta marbuta → ha
}

// Internal alias kept so existing call sites stay valid.
String _normaliseArabic(String s) => normaliseArabic(s);
