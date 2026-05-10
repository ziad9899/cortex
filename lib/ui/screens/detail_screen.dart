import 'package:flutter/material.dart';

import '../../core/date_format.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../widgets/constellation.dart';
import '../widgets/section_header.dart';
import '../widgets/suggestion_row.dart';
import '../widgets/tag_pill.dart';
import '../widgets/top_bar.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.note,
    required this.allNotes,
    required this.lang,
    required this.fontAr,
    required this.onBack,
    required this.onOpenNote,
    required this.onDelete,
  });

  final Note note;
  final List<Note> allNotes;
  final String lang;
  final String fontAr;
  final VoidCallback onBack;
  final void Function(String id) onOpenNote;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    final linked = note.linkedIds
        .map((id) {
          for (final n in allNotes) {
            if (n.id == id) return n;
          }
          return null;
        })
        .whereType<Note>()
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              lang: lang,
              onBack: onBack,
              title: formatDateLabel(note.createdAt, lang),
              action: PopupMenuButton<String>(
                color: const Color(0xFF111111),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                onSelected: (v) {
                  if (v == 'delete') onDelete();
                },
                icon: SizedBox(
                  width: 18, height: 18,
                  child: CustomPaint(painter: _DotsPainter()),
                ),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      lang == 'en' ? 'delete' : 'حذف',
                      style: AppFonts.body(
                        lang, fontAr,
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Directionality(
                      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                      child: Align(
                        alignment: isLtr
                            ? AlignmentDirectional.centerStart
                            : AlignmentDirectional.centerEnd,
                        child: TagPill(kind: note.kind, lang: lang),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                    child: Directionality(
                      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                      child: Text(
                        note.text,
                        textAlign: isLtr ? TextAlign.left : TextAlign.right,
                        style: AppFonts.body(
                          lang, fontAr,
                          fontSize: 22,
                          height: 1.55,
                          fontWeight: FontWeight.w300,
                          color: AppColors.text1,
                        ),
                      ),
                    ),
                  ),
                  if (note.summary != null && note.summary!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Directionality(
                        textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                        child: Column(
                          crossAxisAlignment: isLtr
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.end,
                          children: [
                            Text(
                              lang == 'en' ? '— in one line' : '— في سطر',
                              style: AppFonts.mono(
                                fontSize: 10,
                                color: AppColors.text3,
                                letterSpacing: 1.6,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsetsDirectional.only(start: 12),
                              decoration: BoxDecoration(
                                border: BorderDirectional(
                                  start: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: Text(
                                note.summary!,
                                style: AppFonts.body(
                                  lang, fontAr,
                                  fontSize: 13,
                                  color: AppColors.text2,
                                  fontWeight: FontWeight.w300,
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (note.suggestion != null && note.suggestion!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                      child: SuggestionRow(
                        text: note.suggestion!,
                        lang: lang,
                        fontAr: fontAr,
                      ),
                    ),
                  if (linked.isNotEmpty) ...[
                    SectionHeader(
                      label: lang == 'en' ? 'CONSTELLATION' : 'كوكبة الأفكار',
                      lang: lang,
                      mono: true,
                    ),
                    Constellation(
                      note: note,
                      linked: linked,
                      lang: lang,
                      fontAr: fontAr,
                      onTapNote: onOpenNote,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.5);
    canvas.drawCircle(Offset(size.width / 2, 3), 1.5, p);
    canvas.drawCircle(Offset(size.width / 2, 9), 1.5, p);
    canvas.drawCircle(Offset(size.width / 2, 15), 1.5, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
