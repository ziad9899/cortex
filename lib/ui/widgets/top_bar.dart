import 'package:flutter/material.dart';

import '../../core/theme.dart';

enum TopBarVariant { back, close }

/// Consistent header for overlays (Detail, Input, Voice). 36px round button
/// on the leading side, optional title centered, optional action trailing.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.lang,
    required this.onBack,
    this.title,
    this.action,
    this.variant = TopBarVariant.back,
  });

  final String lang;
  final VoidCallback onBack;
  final String? title;
  final Widget? action;
  final TopBarVariant variant;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(
          children: [
            _RoundButton(
              onTap: onBack,
              child: variant == TopBarVariant.close
                  ? CustomPaint(size: const Size(11, 11), painter: _ClosePainter())
                  : Transform(
                      alignment: Alignment.center,
                      transform: isLtr
                          ? Matrix4.identity()
                          : Matrix4.diagonal3Values(-1, 1, 1),
                      child: CustomPaint(size: const Size(11, 11), painter: _ChevronPainter()),
                    ),
            ),
            Expanded(
              child: Center(
                child: title == null
                    ? const SizedBox.shrink()
                    : Text(
                        title!,
                        style: AppFonts.mono(
                          fontSize: 13,
                          color: AppColors.text2,
                          letterSpacing: 0.4,
                        ),
                      ),
              ),
            ),
            SizedBox(
              width: 36,
              height: 36,
              child: Center(child: action ?? const SizedBox.shrink()),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.5),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(7, 1)
      ..lineTo(2, 5.5)
      ..lineTo(7, 10);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _ClosePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(1, 1), const Offset(10, 10), p);
    canvas.drawLine(const Offset(10, 1), const Offset(1, 10), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
