import 'package:flutter/material.dart';

import '../../core/date_format.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import 'tag_pill.dart';

/// A quiet card. One tap → details. Long-press → delete (handled by parent).
class IdeaCard extends StatefulWidget {
  const IdeaCard({
    super.key,
    required this.note,
    required this.lang,
    required this.fontAr,
    this.onTap,
    this.onLongPress,
    this.dense = false,
  });

  final Note note;
  final String lang;
  final String fontAr;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool dense;

  @override
  State<IdeaCard> createState() => _IdeaCardState();
}

class _IdeaCardState extends State<IdeaCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isLtr = widget.lang == 'en';
    final pad = widget.dense
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 16);
    final linked = widget.note.linkedIds.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: pad,
          decoration: BoxDecoration(
            color: _pressed ? AppColors.surface2 : AppColors.surface1,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.hairSoft, width: 0.5),
          ),
          child: Directionality(
            textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
            child: Column(
              crossAxisAlignment:
                  isLtr ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    TagPill(kind: widget.note.kind, lang: widget.lang),
                    const Spacer(),
                    Text(
                      formatTime(widget.note.createdAt, widget.lang),
                      style: AppFonts.mono(
                        fontSize: 10,
                        color: AppColors.text3,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.note.text,
                  style: AppFonts.body(
                    widget.lang,
                    widget.fontAr,
                    fontSize: 15.5,
                    height: 1.55,
                    fontWeight: FontWeight.w300,
                    color: AppColors.text1,
                  ),
                  textAlign: isLtr ? TextAlign.left : TextAlign.right,
                ),
                if (linked > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _LinkWave(),
                      const SizedBox(width: 6),
                      Text(
                        _linkedLabel(linked, widget.lang),
                        style: AppFonts.body(
                          widget.lang,
                          widget.fontAr,
                          fontSize: 11,
                          color: AppColors.text3,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _linkedLabel(int n, String lang) {
    if (lang == 'en') return 'linked to $n ${n == 1 ? 'idea' : 'ideas'}';
    return 'مرتبط بـ $n ${n == 1 ? 'فكرة' : 'أفكار'}';
  }
}

class _LinkWave extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(11, 6),
      painter: _WavePainter(),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.5);

    final path = Path()
      ..moveTo(0.5, 3)
      ..quadraticBezierTo(2.5, 0.5, 5.5, 3)
      ..quadraticBezierTo(8.5, 5.5, 10.5, 3);
    canvas.drawPath(path, stroke);
    canvas.drawCircle(const Offset(0.5, 3), 1, dot);
    canvas.drawCircle(const Offset(10.5, 3), 1, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
