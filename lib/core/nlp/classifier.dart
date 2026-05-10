import '../../data/models/note.dart';

/// Rule-based classifier. Cheap, offline, and good enough for the small
/// vocabulary a personal thought stream uses. Order matters: tasks before
/// goals before reflections, because deadline-language often overlaps.
NoteKind classifyText(String input) {
  if (input.trim().isEmpty) return NoteKind.idea;
  final s = input.toLowerCase();

  if (_match(s, _taskCues)) return NoteKind.task;
  if (_match(s, _workCues)) return NoteKind.work;
  if (_match(s, _goalCues)) return NoteKind.goal;
  if (_match(s, _reflectCues)) return NoteKind.reflect;
  return NoteKind.idea;
}

bool _match(String s, List<String> needles) {
  for (final n in needles) {
    if (s.contains(n)) return true;
  }
  return false;
}

// Arabic + English cues. Kept short on purpose; the classifier should miss
// quietly rather than over-confidently mislabel.
const _workCues = [
  'مشروع', 'عمل', 'اجتماع', 'عميل', 'شركه', 'صفقه',
  'project', 'business', 'meeting', 'client', 'company', 'deal',
];

const _goalCues = [
  'هدف', 'سأبدا', 'سأ', 'أتعلم', 'أتمرن', 'أبدا', 'أبدأ',
  'goal', 'learn', 'begin', 'aim', 'plan to', 'want to', 'going to',
];

const _reflectCues = [
  'أتأمل', 'تأملت', 'الحياه', 'الوقت', 'علمتني',
  'reflect', 'wonder', 'realize', 'thought about', 'looking back',
];

const _taskCues = [
  'مهمه', 'مهمة', 'غدًا', 'غدا', 'تذكير', 'موعد', 'الساعه', 'الساعة',
  'task', 'tomorrow', 'remind', 'deadline', 'due', 'appointment',
];
