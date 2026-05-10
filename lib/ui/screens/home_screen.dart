import 'package:flutter/material.dart';

import '../../core/date_format.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../widgets/idea_card.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.notes,
    required this.lang,
    required this.fontAr,
    required this.userName,
    required this.onOpenNote,
    required this.onDeleteNote,
  });

  final List<Note> notes;
  final String lang;
  final String fontAr;
  final String userName;
  final void Function(String id) onOpenNote;
  final void Function(Note note) onDeleteNote;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    final now = DateTime.now();
    final greeting = _greeting(now, lang, userName);
    final groups = _groupByDay(notes, lang);

    if (notes.isEmpty) {
      return _EmptyHome(lang: lang, fontAr: fontAr, greeting: greeting);
    }

    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 110),
        children: [
          // header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Column(
              crossAxisAlignment:
                  isLtr ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Text(
                  formatHomeDate(now, lang),
                  style: AppFonts.mono(
                    fontSize: 10,
                    color: AppColors.text3,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  greeting,
                  style: AppFonts.body(
                    lang, fontAr,
                    fontSize: 26,
                    fontWeight: FontWeight.w200,
                    color: AppColors.text1,
                    height: 1.4,
                    letterSpacing: isLtr ? -0.4 : 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lang == 'en'
                      ? '${notes.length} thoughts this week.'
                      : '${notes.length} فكرة هذا الأسبوع.',
                  style: AppFonts.body(
                    lang, fontAr,
                    fontSize: 14,
                    color: AppColors.text3,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          // I notice
          _NoticeCard(lang: lang, fontAr: fontAr, notes: notes),

          // groups
          for (final g in groups) ...[
            SectionHeader(label: g.key, lang: lang, mono: true),
            for (final n in g.notes)
              IdeaCard(
                note: n,
                lang: lang,
                fontAr: fontAr,
                onTap: () => onOpenNote(n.id),
                onLongPress: () => onDeleteNote(n),
              ),
          ],

          // end mark
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            child: Center(
              child: Text(
                '· · ·',
                style: AppFonts.mono(
                  fontSize: 10,
                  color: AppColors.text4,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _greeting(DateTime now, String lang, String userName) {
  final hour = now.hour;
  final name = userName.isEmpty ? (lang == 'en' ? 'friend' : 'صديقي') : userName;
  if (lang == 'en') {
    final part = hour < 5
        ? 'good night'
        : hour < 12
            ? 'good morning'
            : hour < 18
                ? 'good afternoon'
                : 'good evening';
    return '$part, $name.';
  }
  final part = hour < 5
      ? 'ليلة سعيدة'
      : hour < 12
          ? 'صباح الخير'
          : hour < 18
              ? 'مساء النور'
              : 'مساء الخير';
  return '$part، $name.';
}

class _DayGroup {
  _DayGroup(this.key, this.notes);
  final String key;
  final List<Note> notes;
}

List<_DayGroup> _groupByDay(List<Note> notes, String lang) {
  final groups = <_DayGroup>[];
  final byKey = <String, _DayGroup>{};
  for (final n in notes) {
    final key = formatDayKey(n.createdAt, lang);
    final g = byKey.putIfAbsent(key, () {
      final g = _DayGroup(key, []);
      groups.add(g);
      return g;
    });
    g.notes.add(n);
  }
  return groups;
}

/// Quiet first-run state. Same visual language as the rest of the app —
/// nothing flashy, just an invitation.
class _EmptyHome extends StatelessWidget {
  const _EmptyHome({
    required this.lang,
    required this.fontAr,
    required this.greeting,
  });

  final String lang;
  final String fontAr;
  final String greeting;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 24, 36, 32),
        child: Stack(
          children: [
            // Greeting + hint sit at the true vertical centre of the empty
            // canvas — Stack + Center is more deterministic here than a
            // Spacer-balanced Column, which gave a slight upward bias.
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    greeting,
                    textAlign: TextAlign.center,
                    style: AppFonts.body(
                      lang, fontAr,
                      fontSize: 22,
                      fontWeight: FontWeight.w200,
                      color: AppColors.text1,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    lang == 'en'
                        ? 'no thoughts yet. tap + to write your first.'
                        : 'لا أفكار بعد. اضغط + لتكتب أوّل فكرة.',
                    textAlign: TextAlign.center,
                    style: AppFonts.body(
                      lang, fontAr,
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                      color: AppColors.text3,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
            // Privacy reassurance pinned just above the tab bar so it doesn't
            // tug the centred greeting upward.
            Positioned(
              left: 0, right: 0, bottom: 88,
              child: Center(
                child: Text(
                  lang == 'en'
                      ? 'everything stays on this device.'
                      : 'كل شيء يبقى على هذا الجهاز.',
                  textAlign: TextAlign.center,
                  // letterSpacing on RTL Arabic glyphs accumulates after each
                  // character — keep tracking only on the all-caps Latin form.
                  style: lang == 'en'
                      ? AppFonts.mono(
                          fontSize: 10,
                          color: AppColors.text4,
                          letterSpacing: 1.4,
                        )
                      : AppFonts.body(
                          lang, fontAr,
                          fontSize: 11,
                          color: AppColors.text4,
                          fontWeight: FontWeight.w300,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.lang, required this.fontAr, required this.notes});
  final String lang;
  final String fontAr;
  final List<Note> notes;

  @override
  Widget build(BuildContext context) {
    final phrase = _noticePhrase(notes, lang);
    if (phrase == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.hairSoft, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: lang == 'en'
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Text(
              lang == 'en' ? '— I notice' : '— ألاحظ',
              style: AppFonts.mono(
                fontSize: 9,
                color: AppColors.text3,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              phrase,
              style: AppFonts.body(
                lang, fontAr,
                fontSize: 14,
                color: AppColors.text1,
                fontWeight: FontWeight.w300,
                height: 1.6,
              ),
              textAlign: lang == 'en' ? TextAlign.left : TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }

  String? _noticePhrase(List<Note> notes, String lang) {
    if (notes.isEmpty) return null;
    final counts = <NoteKind, int>{};
    for (final n in notes) {
      counts[n.kind] = (counts[n.kind] ?? 0) + 1;
    }
    final top = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (top.isEmpty) return null;
    final topKind = top.first.key;
    if (lang == 'en') {
      switch (topKind) {
        case NoteKind.work:    return 'your thinking has been circling around projects and patience.';
        case NoteKind.idea:    return 'ideas have been arriving in waves lately.';
        case NoteKind.goal:    return 'you have been pointing forward — naming what you want.';
        case NoteKind.reflect: return 'much of this week has been quiet reflection.';
        case NoteKind.task:    return 'you have been organising — turning thoughts into actions.';
      }
    }
    switch (topKind) {
      case NoteKind.work:    return 'تفكيرك هذه الأيام يدور حول المشاريع والصبر.';
      case NoteKind.idea:    return 'الأفكار تأتيك في موجات متتابعة هذه الأيام.';
      case NoteKind.goal:    return 'تشير إلى الأمام — تسمّي ما تريد.';
      case NoteKind.reflect: return 'كثير من هذا الأسبوع كان تأمّلًا هادئًا.';
      case NoteKind.task:    return 'تنظّم — تحوّل الأفكار إلى أفعال.';
    }
  }
}
