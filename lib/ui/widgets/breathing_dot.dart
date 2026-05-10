import 'package:flutter/material.dart';

/// Slow breath — scale 1.0↔1.18 + opacity 0.85↔1.0 over 4s.
/// Used by Onboarding's centerpiece and Voice's recording indicator.
class BreathingDot extends StatefulWidget {
  const BreathingDot({
    super.key,
    this.size = 6,
    this.duration = const Duration(milliseconds: 4000),
    this.glow = false,
    this.color = Colors.white,
  });

  final double size;
  final Duration duration;
  final bool glow;
  final Color color;

  @override
  State<BreathingDot> createState() => _BreathingDotState();
}

class _BreathingDotState extends State<BreathingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(_c.value);
        final scale = 1.0 + 0.18 * t;
        final opacity = 0.85 + 0.15 * t;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: opacity),
              shape: BoxShape.circle,
              boxShadow: widget.glow
                  ? [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.4),
                        blurRadius: 24,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      },
    );
  }
}
