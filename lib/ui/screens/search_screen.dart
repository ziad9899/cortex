import 'package:flutter/material.dart';

import '../../core/nlp/keywords.dart';
import '../../core/nlp/tokenizer.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../widgets/idea_card.dart';
import '../widgets/section_header.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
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
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Note> get _filtered {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return widget.notes;
    final q = normaliseArabic(raw.toLowerCase());
    return widget.notes
        .where((n) => normaliseArabic(n.text.toLowerCase()).contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isLtr = lang == 'en';
    final q = _controller.text.trim();
    final filtered = _filtered;
    final suggestions = extractTopKeywords(widget.notes, max: 4, minLength: 3, minCount: 1);

    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 110),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface1,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.hairSoft, width: 0.5),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 14, height: 14,
                    child: CustomPaint(painter: _SearchIconPainter()),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: (_) => setState(() {}),
                      textAlign: isLtr ? TextAlign.left : TextAlign.right,
                      style: AppFonts.body(
                        lang, widget.fontAr,
                        fontSize: 15,
                        fontWeight: FontWeight.w300,
                        color: AppColors.text1,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        hintText: lang == 'en' ? 'search your mind' : 'ابحث في ذهنك',
                        hintStyle: AppFonts.body(
                          lang, widget.fontAr,
                          fontSize: 15,
                          color: AppColors.text3,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (q.isEmpty && suggestions.isNotEmpty) ...[
            SectionHeader(
              label: lang == 'en' ? 'RECENT' : 'بحوث سابقة',
              lang: lang,
              mono: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in suggestions)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _controller.text = s.word;
                        _controller.selection = TextSelection.collapsed(offset: s.word.length);
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.surface1,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.hairSoft, width: 0.5),
                        ),
                        child: Text(
                          s.word,
                          style: AppFonts.body(
                            lang, widget.fontAr,
                            fontSize: 12,
                            color: AppColors.text2,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          SectionHeader(
            label: q.isNotEmpty
                ? (lang == 'en'
                    ? '${filtered.length} RESULTS'
                    : '${filtered.length} نتيجة')
                : (lang == 'en' ? 'ALL NOTES' : 'كل الأفكار'),
            lang: lang,
            mono: true,
          ),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                lang == 'en' ? 'nothing found.' : 'لا شيء.',
                style: AppFonts.body(
                  lang, widget.fontAr,
                  fontSize: 13,
                  color: AppColors.text3,
                  fontWeight: FontWeight.w300,
                ),
              ),
            )
          else
            for (final n in filtered)
              IdeaCard(
                note: n,
                lang: lang,
                fontAr: widget.fontAr,
                onTap: () => widget.onOpenNote(n.id),
              ),
        ],
      ),
    );
  }
}

class _SearchIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(6, 6), 4.5, p);
    canvas.drawLine(const Offset(9, 9), const Offset(13, 13), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
