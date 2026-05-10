import 'package:flutter/material.dart';

/// Stylised Cortex "C" mark — same path the web favicon uses, rendered with
/// Skia so it stays crisp on every density without an SVG dependency.
class CortexLogoMark extends StatelessWidget {
  const CortexLogoMark({
    super.key,
    this.size = 32,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CortexPainter(color),
    );
  }
}

class _CortexPainter extends CustomPainter {
  _CortexPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // The SVG path is authored on a 512x512 grid; scale to whatever the
    // CustomPaint was given.
    final scale = size.width / 512;
    canvas.scale(scale);

    final fill = Paint()..color = color;

    final c = Path()
      ..moveTo(348, 116)
      ..cubicTo(268, 96, 174, 132, 138, 224)
      ..cubicTo(96, 332, 158, 432, 268, 432)
      ..cubicTo(332, 432, 388, 408, 416, 360)
      ..lineTo(412, 354)
      ..cubicTo(380, 380, 332, 392, 290, 384)
      ..cubicTo(218, 372, 178, 312, 178, 244)
      ..cubicTo(178, 184, 220, 138, 274, 132)
      ..cubicTo(312, 128, 344, 144, 364, 174)
      ..lineTo(372, 168)
      ..cubicTo(376, 152, 366, 122, 348, 116)
      ..close();
    canvas.drawPath(c, fill);

    canvas.drawCircle(const Offset(384, 172), 14, fill);
  }

  @override
  bool shouldRepaint(covariant _CortexPainter old) => old.color != color;
}

/// Minimalist Apple silhouette — abstract enough to read as the platform
/// without infringing on Apple's trademark glyph.
class AppleMark extends StatelessWidget {
  const AppleMark({super.key, this.size = 18, this.color = Colors.white});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ApplePainter(color),
    );
  }
}

class _ApplePainter extends CustomPainter {
  _ApplePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.scale(scale);

    final body = Paint()..color = color;

    // Apple-like profile: two stacked rounded lobes with a small notch
    // at top-right and a leaf above. Hand-tuned cubic curves.
    final apple = Path()
      ..moveTo(12, 6.5)
      ..cubicTo(13, 5.3, 14.5, 4.8, 16, 5)
      ..cubicTo(15.8, 6.3, 14.7, 7.3, 13.4, 7.4)
      ..cubicTo(15.6, 7.6, 18, 9.3, 18, 12.6)
      ..cubicTo(18, 15.7, 16.5, 18.5, 14.4, 19.7)
      ..cubicTo(13.4, 20.3, 12.5, 20, 11.5, 19.6)
      ..cubicTo(10.5, 19.2, 9.7, 19, 8.6, 19.6)
      ..cubicTo(7.4, 20.3, 6.5, 19.9, 5.6, 19)
      ..cubicTo(2.9, 16.3, 3.4, 10.6, 7.6, 9.3)
      ..cubicTo(9, 8.9, 10.2, 9.4, 11.1, 9.7)
      ..cubicTo(11.6, 9.9, 12, 9.4, 12, 8.9)
      ..close();
    canvas.drawPath(apple, body);

    // Tiny leaf
    final leaf = Path()
      ..moveTo(13, 5)
      ..cubicTo(13.3, 3.6, 14.5, 2.7, 15.7, 2.5)
      ..cubicTo(15.4, 3.8, 14.5, 4.7, 13.2, 5)
      ..close();
    canvas.drawPath(leaf, body);
  }

  @override
  bool shouldRepaint(covariant _ApplePainter old) => old.color != color;
}

/// Google Play triangle — recognisable as Android distribution without
/// reproducing the full multicolour Play Store mark.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 18, this.color = Colors.white});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GooglePainter(color),
    );
  }
}

class _GooglePainter extends CustomPainter {
  _GooglePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.scale(scale);
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    // Play triangle outline
    final play = Path()
      ..moveTo(7, 4)
      ..lineTo(18, 12)
      ..lineTo(7, 20)
      ..close();
    canvas.drawPath(play, stroke);

    // Subtle internal accent — a vertical seam down the triangle
    canvas.drawLine(const Offset(7, 4), const Offset(7, 20), stroke);
  }

  @override
  bool shouldRepaint(covariant _GooglePainter old) => old.color != color;
}
