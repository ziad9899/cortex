import 'package:flutter/material.dart';

import '../../data/models/note.dart';
import '../tags.dart';

/// Tiny geometric mark per note kind. Drawn with CustomPaint so it scales
/// crisply at any size and stays hairline-thin on hi-dpi.
class TagGlyph extends StatelessWidget {
  const TagGlyph({
    super.key,
    required this.kind,
    this.size = 8,
    this.opacity = 0.9,
  });

  final NoteKind kind;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(
        glyph: kTagMeta[kind]!.glyph,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({required this.glyph, required this.color});

  final String glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final fill = Paint()..color = color;

    final s = size.width;
    final inset = 1.0;

    switch (glyph) {
      case 'square':
        canvas.drawRect(
          Rect.fromLTWH(inset, inset, s - inset * 2, s - inset * 2),
          stroke,
        );
        break;
      case 'diamond':
        final path = Path()
          ..moveTo(s / 2, inset)
          ..lineTo(s - inset, s / 2)
          ..lineTo(s / 2, s - inset)
          ..lineTo(inset, s / 2)
          ..close();
        canvas.drawPath(path, stroke);
        break;
      case 'triangle':
        final path = Path()
          ..moveTo(s / 2, inset)
          ..lineTo(s - inset, s - inset)
          ..lineTo(inset, s - inset)
          ..close();
        canvas.drawPath(path, stroke);
        break;
      case 'circle':
        canvas.drawCircle(Offset(s / 2, s / 2), s / 2 - inset, stroke);
        break;
      case 'bar':
      default:
        canvas.drawRect(
          Rect.fromLTWH(inset, s / 2 - 0.6, s - inset * 2, 1.2),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
