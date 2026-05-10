import 'package:flutter/material.dart';

/// Three rings staggered by 0.8s that scale 0.6→2.8 and fade out — the visual
/// language for "I'm listening". Stops drawing when [active] is false.
class RippleField extends StatefulWidget {
  const RippleField({super.key, required this.active, this.radius = 40});

  final bool active;
  final double radius;

  @override
  State<RippleField> createState() => _RippleFieldState();
}

class _RippleFieldState extends State<RippleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void didUpdateWidget(covariant RippleField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.active && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        return SizedBox.expand(
          child: CustomPaint(
            painter: _RipplePainter(progress: _c.value, baseRadius: widget.radius),
          ),
        );
      },
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.progress, required this.baseRadius});

  final double progress;
  final double baseRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // three rings offset by 1/3 of the cycle
    for (var i = 0; i < 3; i++) {
      final p = (progress + i / 3) % 1.0;
      final scale = 0.6 + (2.8 - 0.6) * p; // 0.6 → 2.8
      final opacity = (1 - p) * 0.5;
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: opacity.clamp(0, 0.5))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5;
      canvas.drawCircle(center, baseRadius * scale, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RipplePainter old) =>
      old.progress != progress || old.baseRadius != baseRadius;
}
