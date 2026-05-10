import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models/note.dart';
import 'tag_glyph.dart';

/// Circular orbit of linked notes around a centre point — quieter than a
/// full graph view, communicates "things connect here" at a glance.
class Constellation extends StatelessWidget {
  const Constellation({
    super.key,
    required this.note,
    required this.linked,
    required this.lang,
    required this.fontAr,
    required this.onTapNote,
  });

  final Note note;
  final List<Note> linked;
  final String lang;
  final String fontAr;
  final void Function(String id) onTapNote;

  @override
  Widget build(BuildContext context) {
    if (linked.isEmpty) return const SizedBox.shrink();
    final isLtr = lang == 'en';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: LayoutBuilder(
              builder: (_, c) {
                final W = c.maxWidth;
                final H = 160.0;
                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _LinesPainter(
                          width: W,
                          height: H,
                          count: linked.length,
                        ),
                      ),
                    ),
                    _Core(),
                    ..._satellites(W, H),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Directionality(
            textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
            child: Column(
              children: linked.map((l) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTapNote(l.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.hairSoft, width: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        TagGlyph(kind: l.kind, size: 8, opacity: 0.5),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.body(
                              lang, fontAr,
                              fontSize: 13,
                              color: AppColors.text2,
                              fontWeight: FontWeight.w300,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _satellites(double W, double H) {
    final cx = W / 2, cy = H / 2;
    final n = math.max(linked.length, 3);
    return [
      for (var i = 0; i < linked.length; i++)
        Builder(builder: (_) {
          final a = (i / n) * math.pi * 2 - math.pi / 2;
          final r = 60 + (i % 2) * 12.0;
          final dx = cx + math.cos(a) * r;
          final dy = cy + math.sin(a) * r;
          return Positioned(
            left: dx - 14,
            top: dy - 14,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTapNote(linked[i].id),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                    width: 0.5,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 3.6, height: 3.6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
    ];
  }
}

class _Core extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Center(
        child: Container(
          width: 6, height: 6,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _LinesPainter extends CustomPainter {
  _LinesPainter({required this.width, required this.height, required this.count});
  final double width;
  final double height;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = width / 2, cy = height / 2;
    final n = math.max(count, 3);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 0.5;

    for (var i = 0; i < count; i++) {
      final a = (i / n) * math.pi * 2 - math.pi / 2;
      final r = 60 + (i % 2) * 12.0;
      final dx = cx + math.cos(a) * r;
      final dy = cy + math.sin(a) * r;
      _drawDashedLine(canvas, Offset(cx, cy), Offset(dx, dy), paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 2.0, gap = 3.0;
    final distance = (b - a).distance;
    final unit = (b - a) / distance;
    double drawn = 0;
    bool penDown = true;
    while (drawn < distance) {
      final step = penDown ? dash : gap;
      final next = (drawn + step).clamp(0.0, distance);
      if (penDown) {
        canvas.drawLine(a + unit * drawn, a + unit * next, paint);
      }
      drawn = next;
      penDown = !penDown;
    }
  }

  @override
  bool shouldRepaint(covariant _LinesPainter old) =>
      old.count != count || old.width != width || old.height != height;
}
