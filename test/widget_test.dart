import 'package:flutter_test/flutter_test.dart';

import 'package:cortex/core/nlp/classifier.dart';
import 'package:cortex/core/nlp/similarity.dart';
import 'package:cortex/core/nlp/keywords.dart';
import 'package:cortex/core/nlp/tokenizer.dart';
import 'package:cortex/data/models/note.dart';

void main() {
  test('classifier picks task when a deadline word appears', () {
    expect(classifyText('اجتماع غدًا الساعة ١٠'), NoteKind.task);
    expect(classifyText('remind me tomorrow at 10'), NoteKind.task);
  });

  test('classifier picks work for project language', () {
    expect(classifyText('عندي فكرة مشروع جديد'), NoteKind.work);
    expect(classifyText('client meeting next week'), NoteKind.work);
  });

  test('classifier defaults to idea when nothing matches', () {
    expect(classifyText('شيء جميل خطر في بالي'), NoteKind.idea);
  });

  test('similarity catches obvious overlap', () {
    final now = DateTime.now();
    final pool = [
      Note(id: 'a', text: 'مشروع مغسلة سيارات في الحي', kind: NoteKind.work, createdAt: now),
      Note(id: 'b', text: 'الصبر مفتاح الفرج', kind: NoteKind.reflect, createdAt: now),
    ];
    final hits = findRelated('مشروع مغسلة جديدة في الحي القريب', pool);
    expect(hits.isNotEmpty, true);
    expect(hits.first.note.id, 'a');
  });

  test('arabic normaliser collapses common variants', () {
    expect(normaliseArabic('أتأمل'), normaliseArabic('اتأمل'));
    expect(normaliseArabic('ﺗـﻌـﻠـﻤـﺖ'.replaceAll(RegExp(r'\s'), '')), isNot(equals('')));
    expect(normaliseArabic('مغسلة'), 'مغسله');
  });

  test('keyword extractor returns recurring tokens', () {
    final now = DateTime.now();
    final notes = [
      Note(id: '1', text: 'مشروع مغسلة سيارات', kind: NoteKind.work, createdAt: now),
      Note(id: '2', text: 'فكرة مشروع جديد', kind: NoteKind.idea, createdAt: now),
      Note(id: '3', text: 'مشروع صغير من البيت', kind: NoteKind.idea, createdAt: now),
    ];
    final kw = extractTopKeywords(notes);
    expect(kw.isNotEmpty, true);
    expect(kw.first.word, 'مشروع');
  });
}
