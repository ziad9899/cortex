import 'package:flutter/material.dart';

import '../../core/date_format.dart';
import '../../core/nlp/keywords.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../tags.dart';
import '../widgets/idea_card.dart';
import '../widgets/section_header.dart';
import '../widgets/tag_pill.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({
    super.key,
    required this.notes,
    required this.lang,
    required this.fontAr,
    required this.onOpenNote,
  });

  final List<Note> notes;
  final String lang;
  final String fontAr;
  final void Function(String id) onOpenNote;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    final counts = <NoteKind, int>{};
    for (final n in notes) {
      counts[n.kind] = (counts[n.kind] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topKind = sorted.isNotEmpty ? sorted.first.key : NoteKind.idea;

    final keywords = extractTopKeywords(notes, max: 5);

    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 110),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Column(
              crossAxisAlignment:
                  isLtr ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Text(
                  '${lang == 'en' ? 'TODAY' : 'اليوم'} · ${formatHomeDate(DateTime.now(), lang)}',
                  style: AppFonts.mono(
                    fontSize: 10,
                    color: AppColors.text3,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lang == 'en' ? 'a quiet day of thought.' : 'يومٌ هادئ من التفكير.',
                  style: AppFonts.body(
                    lang, fontAr,
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                    color: AppColors.text1,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          // prose recap
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _ProseRecap(
              notes: notes,
              topKind: topKind,
              lang: lang,
              fontAr: fontAr,
            ),
          ),
          // word cloud
          if (keywords.isNotEmpty) ...[
            SectionHeader(
              label: lang == 'en' ? 'WORDS THAT RETURNED' : 'كلمات تكرّرت',
              lang: lang,
              mono: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < keywords.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.hair, width: 0.5),
                      ),
                      child: Text(
                        keywords[i].word,
                        style: AppFonts.body(
                          lang, fontAr,
                          fontSize: 12 + (5 - i) * 0.6,
                          color: Colors.white.withValues(alpha: (0.95 - i * 0.13).clamp(0.4, 1.0)),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          // distribution bars
          SectionHeader(
            label: lang == 'en' ? 'WHAT YOU THOUGHT ABOUT' : 'فيما كنت تفكّر',
            lang: lang,
            mono: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                for (final e in sorted) _DistRow(
                  kind: e.key,
                  count: e.value,
                  pct: notes.isEmpty ? 0 : e.value / notes.length,
                  lang: lang,
                ),
              ],
            ),
          ),
          // worth revisiting
          if (notes.isNotEmpty) ...[
            SectionHeader(
              label: lang == 'en' ? 'WORTH REVISITING' : 'تستحقّ المراجعة',
              lang: lang,
              mono: true,
            ),
            IdeaCard(
              note: notes.first,
              lang: lang,
              fontAr: fontAr,
              onTap: () => onOpenNote(notes.first.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProseRecap extends StatelessWidget {
  const _ProseRecap({
    required this.notes,
    required this.topKind,
    required this.lang,
    required this.fontAr,
  });

  final List<Note> notes;
  final NoteKind topKind;
  final String lang;
  final String fontAr;

  static const _moodAr = {
    NoteKind.work: 'مركّز',
    NoteKind.idea: 'متدفّق',
    NoteKind.goal: 'طموح',
    NoteKind.reflect: 'هادئ',
    NoteKind.task: 'منظّم',
  };
  static const _moodEn = {
    NoteKind.work: 'focused',
    NoteKind.idea: 'flowing',
    NoteKind.goal: 'aspiring',
    NoteKind.reflect: 'calm',
    NoteKind.task: 'organized',
  };

  @override
  Widget build(BuildContext context) {
    final n = notes.length;
    final meta = kTagMeta[topKind]!;
    final mood = (lang == 'en' ? _moodEn : _moodAr)[topKind] ?? '';
    final style = AppFonts.body(
      lang, fontAr,
      fontSize: 17,
      height: 1.75,
      fontWeight: FontWeight.w300,
      color: AppColors.text2,
    );
    final bold = style.copyWith(color: AppColors.text1);

    return Text.rich(
      lang == 'en'
          ? TextSpan(children: [
              const TextSpan(text: 'You wrote '),
              TextSpan(text: '$n notes', style: bold),
              const TextSpan(text: '. Most of your thinking circled around '),
              TextSpan(text: meta.en, style: bold),
              const TextSpan(text: '. The mood underneath felt '),
              TextSpan(text: mood, style: bold),
              const TextSpan(text: '.'),
            ])
          : TextSpan(children: [
              const TextSpan(text: 'كتبت '),
              TextSpan(text: '$n ملاحظات', style: bold),
              const TextSpan(text: '. أكثر تفكيرك دار حول '),
              TextSpan(text: meta.ar, style: bold),
              const TextSpan(text: '. الإحساس العام كان '),
              TextSpan(text: mood, style: bold),
              const TextSpan(text: '.'),
            ]),
      style: style,
    );
  }
}

class _DistRow extends StatelessWidget {
  const _DistRow({
    required this.kind,
    required this.count,
    required this.pct,
    required this.lang,
  });

  final NoteKind kind;
  final int count;
  final double pct;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.hairSoft, width: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Align(
              alignment: isLtr
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.centerEnd,
              child: TagPill(kind: kind, lang: lang),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: AppColors.hairSoft,
                borderRadius: BorderRadius.circular(1),
              ),
              child: FractionallySizedBox(
                alignment: isLtr
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                widthFactor: pct.clamp(0.0, 1.0),
                child: Container(
                  height: 2,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 24,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: AppFonts.mono(
                fontSize: 11,
                color: AppColors.text2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
