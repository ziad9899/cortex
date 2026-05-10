import '../data/models/note.dart';

/// Display metadata for each note kind. Used by glyph painter + pill text.
class TagMeta {
  const TagMeta({required this.ar, required this.en, required this.glyph});
  final String ar;
  final String en;
  final String glyph;

  String label(String lang) => lang == 'en' ? en : ar;
}

const Map<NoteKind, TagMeta> kTagMeta = {
  NoteKind.work:    TagMeta(ar: 'عمل',   en: 'work',       glyph: 'square'),
  NoteKind.idea:    TagMeta(ar: 'فكرة',  en: 'idea',       glyph: 'diamond'),
  NoteKind.goal:    TagMeta(ar: 'هدف',   en: 'goal',       glyph: 'triangle'),
  NoteKind.reflect: TagMeta(ar: 'تأمّل', en: 'reflection', glyph: 'circle'),
  NoteKind.task:    TagMeta(ar: 'مهمة',  en: 'task',       glyph: 'bar'),
};
