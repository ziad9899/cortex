import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/nlp/classifier.dart';
import '../../core/nlp/similarity.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../tags.dart';
import '../widgets/suggestion_row.dart';
import '../widgets/tag_pill.dart';
import '../widgets/top_bar.dart';

/// Full-screen overlay. The text pours in, and after a 900ms pause the app
/// quietly shows "what it noticed" — kind + suggestion + related.
class InputScreen extends StatefulWidget {
  const InputScreen({
    super.key,
    required this.lang,
    required this.fontAr,
    required this.pool,
    required this.onClose,
    required this.onSave,
    required this.onSwitchToVoice,
  });

  final String lang;
  final String fontAr;
  final List<Note> pool;
  final VoidCallback onClose;
  final void Function(String text, NoteKind kind) onSave;
  final VoidCallback onSwitchToVoice;

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _pauseTimer;
  Timer? _demoTimer;
  bool _pause = false;
  NoteKind? _kind;
  List<RelatedHit> _related = const [];

  static const _demoTextAr = 'عندي فكرة مشروع مغسلة سيارات في الحي القريب';
  static const _demoTextEn =
      'I have an idea for a car wash business in the nearby neighborhood';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _focus.dispose();
    _pauseTimer?.cancel();
    _demoTimer?.cancel();
    super.dispose();
  }

  void _onChanged() {
    final v = _controller.text;
    setState(() {
      _kind = v.length >= 6 ? classifyText(v) : null;
      _related = v.length >= 10 ? findRelated(v, widget.pool, max: 2) : const [];
      _pause = false;
    });
    _pauseTimer?.cancel();
    if (v.length >= 8) {
      _pauseTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => _pause = true);
      });
    }
  }

  void _runDemo() {
    _demoTimer?.cancel();
    final text = widget.lang == 'en' ? _demoTextEn : _demoTextAr;
    _controller.text = '';
    var i = 0;
    _demoTimer = Timer.periodic(const Duration(milliseconds: 38), (t) {
      i++;
      if (i > text.length) {
        t.cancel();
        return;
      }
      _controller.text = text.substring(0, i);
      _controller.selection = TextSelection.collapsed(offset: i);
    });
  }

  void _save() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    widget.onSave(t, _kind ?? classifyText(t));
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isLtr = lang == 'en';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              lang: lang,
              variant: TopBarVariant.close,
              onBack: widget.onClose,
              title: lang == 'en' ? 'NEW NOTE' : 'جديد',
              action: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _runDemo,
                child: Text(
                  lang == 'en' ? 'DEMO' : 'مثال',
                  style: AppFonts.mono(
                    fontSize: 11,
                    color: AppColors.text3,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                children: [
                  Directionality(
                    textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      maxLines: null,
                      minLines: 5,
                      cursorColor: Colors.white.withValues(alpha: 0.85),
                      style: AppFonts.body(
                        lang, widget.fontAr,
                        fontSize: 22,
                        height: 1.55,
                        fontWeight: FontWeight.w300,
                        color: AppColors.text1,
                      ),
                      textAlign: isLtr ? TextAlign.left : TextAlign.right,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: lang == 'en'
                            ? 'what is on your mind?'
                            : 'ما الذي في بالك الآن؟',
                        hintStyle: AppFonts.body(
                          lang, widget.fontAr,
                          fontSize: 22,
                          color: AppColors.text3,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  AnimatedSlide(
                    offset: (_pause && _kind != null) ? Offset.zero : const Offset(0, 0.02),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOut,
                    child: AnimatedOpacity(
                      opacity: (_pause && _kind != null) ? 1 : 0,
                      duration: const Duration(milliseconds: 600),
                      child: IgnorePointer(
                        ignoring: !(_pause && _kind != null),
                        child: _UnderstandingPanel(
                          lang: lang,
                          fontAr: widget.fontAr,
                          kind: _kind,
                          related: _related,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _Footer(
              lang: lang, fontAr: widget.fontAr,
              hasText: _controller.text.trim().isNotEmpty,
              onMic: widget.onSwitchToVoice,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnderstandingPanel extends StatelessWidget {
  const _UnderstandingPanel({
    required this.lang,
    required this.fontAr,
    required this.kind,
    required this.related,
  });

  final String lang;
  final String fontAr;
  final NoteKind? kind;
  final List<RelatedHit> related;

  @override
  Widget build(BuildContext context) {
    if (kind == null) return const SizedBox.shrink();
    final meta = kTagMeta[kind]!;
    String? suggestion;
    if (lang == 'en') {
      suggestion = switch (kind!) {
        NoteKind.work => 'turn this into a project?',
        NoteKind.goal => 'track this as a goal?',
        NoteKind.task => 'add a reminder?',
        _ => null,
      };
    } else {
      suggestion = switch (kind!) {
        NoteKind.work => 'هل تريد تحويلها إلى مشروع؟',
        NoteKind.goal => 'تتبّع كهدف؟',
        NoteKind.task => 'إضافة تذكير؟',
        _ => null,
      };
    }

    return Column(
      crossAxisAlignment:
          lang == 'en' ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          lang == 'en' ? '— I am noticing' : '— ألاحظ',
          style: AppFonts.mono(
            fontSize: 10,
            color: AppColors.text3,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TagPill(kind: kind!, lang: lang),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                lang == 'en'
                    ? 'looks like a ${meta.en}'
                    : 'يبدو أنها ${meta.ar}',
                style: AppFonts.body(
                  lang, fontAr,
                  fontSize: 13,
                  color: AppColors.text2,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (suggestion != null)
          SuggestionRow(text: suggestion, lang: lang, fontAr: fontAr),
        if (related.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            lang == 'en' ? '— linked to' : '— مرتبط بـ',
            style: AppFonts.mono(
              fontSize: 10,
              color: AppColors.text3,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 10),
          for (final r in related)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.hairSoft, width: 0.5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Text(
                      '↳',
                      style: AppFonts.mono(
                        fontSize: 10,
                        color: AppColors.text3,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      r.note.text,
                      style: AppFonts.body(
                        lang, fontAr,
                        fontSize: 13,
                        color: AppColors.text2,
                        fontWeight: FontWeight.w300,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.lang,
    required this.fontAr,
    required this.hasText,
    required this.onMic,
    required this.onSave,
  });

  final String lang;
  final String fontAr;
  final bool hasText;
  final VoidCallback onMic;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        border: Border(top: BorderSide(color: AppColors.hairSoft, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onMic,
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.5),
              ),
              child: CustomPaint(painter: _MicPainter()),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: hasText ? onSave : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: hasText ? Colors.white.withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                lang == 'en' ? 'save' : 'حفظ',
                style: AppFonts.body(
                  lang, fontAr,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: hasText ? Colors.black : AppColors.text3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cx = size.width / 2, cy = size.height / 2;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 3, cy - 8, 6, 10),
      const Radius.circular(3),
    );
    canvas.drawRRect(body, paint);
    final arc = Path()
      ..moveTo(cx - 6, cy)
      ..cubicTo(cx - 6, cy + 5, cx - 2, cy + 6, cx, cy + 6)
      ..cubicTo(cx + 2, cy + 6, cx + 6, cy + 5, cx + 6, cy)
      ..moveTo(cx, cy + 6)
      ..lineTo(cx, cy + 8);
    canvas.drawPath(arc, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
