import 'package:flutter/material.dart';

enum AppTab { home, summary, search, profile }

/// Bottom tab bar — 4 quiet icons with a big white add button in the centre.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.active,
    required this.onChange,
    required this.onAdd,
  });

  final AppTab active;
  final ValueChanged<AppTab> onChange;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.94),
          ],
          stops: const [0, 0.6],
        ),
      ),
      child: SizedBox(
        height: 56,
        // 18px inner padding matches the original web prototype — keeps the
        // outer icons hugged to the safe zone instead of floating against the
        // device edge.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
            _TabIcon(
              kind: 'home',
              active: active == AppTab.home,
              onTap: () => onChange(AppTab.home),
            ),
            _TabIcon(
              kind: 'pulse',
              active: active == AppTab.summary,
              onTap: () => onChange(AppTab.summary),
            ),
            _AddButton(onTap: onAdd),
            _TabIcon(
              kind: 'search',
              active: active == AppTab.search,
              onTap: () => onChange(AppTab.search),
            ),
            _TabIcon(
              kind: 'person',
              active: active == AppTab.profile,
              onTap: () => onChange(AppTab.profile),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.kind, required this.active, required this.onTap});
  final String kind;
  final bool active;
  final VoidCallback onTap;

  /// Bilingual accessibility label for each tab — VoiceOver / TalkBack reads
  /// these instead of guessing from the painted glyph.
  String _label(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    switch (kind) {
      case 'home':    return isArabic ? 'الرئيسية' : 'Home';
      case 'pulse':   return isArabic ? 'الملخّص' : 'Summary';
      case 'search':  return isArabic ? 'البحث' : 'Search';
      case 'person':  return isArabic ? 'الملف الشخصي' : 'Profile';
    }
    return kind;
  }

  @override
  Widget build(BuildContext context) {
    final c = active ? Colors.white.withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.32);
    return Semantics(
      label: _label(context),
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: ExcludeSemantics(
            child: CustomPaint(
              size: const Size(22, 22),
              painter: _TabIconPainter(kind, c),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabIconPainter extends CustomPainter {
  _TabIconPainter(this.kind, this.color);
  final String kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;

    switch (kind) {
      case 'home':
        canvas.drawCircle(const Offset(11, 11), 2.4, fill);
        canvas.drawCircle(
          const Offset(11, 11),
          6.5,
          Paint()
            ..color = color.withValues(alpha: 0.5)
            ..strokeWidth = 1.4
            ..style = PaintingStyle.stroke,
        );
        break;
      case 'pulse':
        final path = Path()
          ..moveTo(2, 11)
          ..lineTo(6, 11)
          ..lineTo(8, 6)
          ..lineTo(11, 16)
          ..lineTo(13, 9)
          ..lineTo(15, 11)
          ..lineTo(20, 11);
        canvas.drawPath(path, stroke);
        break;
      case 'search':
        canvas.drawCircle(const Offset(9.5, 9.5), 6, stroke);
        canvas.drawLine(const Offset(14, 14), const Offset(19, 19), stroke);
        break;
      case 'person':
        canvas.drawCircle(const Offset(11, 8), 3.4, stroke);
        final body = Path()
          ..moveTo(4.5, 19)
          ..cubicTo(5.5, 14.5, 16.5, 14.5, 17.5, 19);
        canvas.drawPath(body, stroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _TabIconPainter old) =>
      old.kind != kind || old.color != color;
}

class _AddButton extends StatefulWidget {
  const _AddButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label: isArabic ? 'أضف فكرة جديدة' : 'Add a new note',
      button: true,
      child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: CustomPaint(painter: _PlusPainter()),
        ),
      ),
      ),
    );
  }
}

class _PlusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx, cy - 7), Offset(cx, cy + 7), stroke);
    canvas.drawLine(Offset(cx - 7, cy), Offset(cx + 7, cy), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
