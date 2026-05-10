import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/nlp/classifier.dart';
import '../../core/speech/speech_service.dart';
import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../widgets/breathing_dot.dart';
import '../widgets/ripple_field.dart';
import '../widgets/tag_pill.dart';
import '../widgets/top_bar.dart';

/// Voice capture screen. Tries the platform STT; if it can't initialise
/// (simulator, denied perms, no engine), falls back to a typing-style mock
/// so the screen still demonstrates the experience.
class VoiceScreen extends StatefulWidget {
  const VoiceScreen({
    super.key,
    required this.lang,
    required this.fontAr,
    required this.speech,
    required this.onClose,
    required this.onSave,
  });

  final String lang;
  final String fontAr;
  final SpeechService speech;
  final VoidCallback onClose;
  final void Function(String text, NoteKind kind) onSave;

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  bool _recording = false;
  bool _done = false;
  bool _unavailable = false;
  String _text = '';
  int _seconds = 0;
  Timer? _secondTimer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _secondTimer?.cancel();
    widget.speech.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final ok = await widget.speech.start(
      lang: widget.lang,
      onPartial: (t) {
        if (!mounted) return;
        setState(() => _text = t);
      },
      onFinal: (t) {
        if (!mounted) return;
        setState(() {
          _text = t;
          _recording = false;
          _done = true;
        });
        _secondTimer?.cancel();
      },
    );

    if (!mounted) return;
    if (!ok) {
      // Speech unavailable (no engine, permission denied, simulator, etc.) —
      // surface it honestly. No fake transcript is fabricated.
      setState(() => _unavailable = true);
      return;
    }
    setState(() => _recording = true);
    _secondTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
  }

  Future<void> _stop() async {
    _secondTimer?.cancel();
    await widget.speech.stop();
    if (!mounted) return;
    setState(() {
      _recording = false;
      _done = true;
    });
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isLtr = lang == 'en';

    if (_unavailable) return _UnavailableScreen(lang: lang, fontAr: widget.fontAr, onClose: widget.onClose);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              lang: lang,
              variant: TopBarVariant.close,
              onBack: widget.onClose,
              title: _recording
                  ? (lang == 'en' ? 'LISTENING' : 'يستمع')
                  : (lang == 'en' ? 'TRANSCRIPT' : 'النصّ'),
              action: Text(
                _fmt(_seconds),
                style: AppFonts.mono(
                  fontSize: 11,
                  color: AppColors.text2,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            // visualisation
            SizedBox(
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RippleField(active: _recording),
                  BreathingDot(
                    size: 14,
                    glow: _recording,
                    color: _recording
                        ? Colors.white.withValues(alpha: 0.96)
                        : Colors.white.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ),
            // streaming text
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Directionality(
                  textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                  child: Column(
                    crossAxisAlignment: isLtr
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      if (_text.isEmpty && !_done)
                        Text(
                          lang == 'en'
                              ? 'speak — your words will appear here'
                              : 'تحدّث — ستظهر كلماتك هنا',
                          style: AppFonts.body(
                            lang, widget.fontAr,
                            fontSize: 18,
                            color: AppColors.text3,
                            fontWeight: FontWeight.w300,
                            height: 1.7,
                          ),
                        )
                      else
                        _StreamingText(
                          text: _text,
                          showCaret: _recording,
                          lang: lang,
                          fontAr: widget.fontAr,
                        ),
                      if (_done) ...[
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.only(top: 20),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppColors.hairSoft, width: 0.5),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: isLtr
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.end,
                            children: [
                              Text(
                                lang == 'en' ? '— summary' : '— ملخّص',
                                style: AppFonts.mono(
                                  fontSize: 10,
                                  color: AppColors.text3,
                                  letterSpacing: 1.6,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _summary(_text, lang),
                                style: AppFonts.body(
                                  lang, widget.fontAr,
                                  fontSize: 14,
                                  color: AppColors.text2,
                                  fontWeight: FontWeight.w300,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 14),
                              TagPill(kind: classifyText(_text), lang: lang),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _recording
                    ? [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _stop,
                          child: Container(
                            width: 64, height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.96),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Container(
                                width: 16, height: 16,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ]
                    : [
                        _Pill(
                          label: lang == 'en' ? 'discard' : 'تجاهل',
                          onTap: widget.onClose,
                          lang: lang, fontAr: widget.fontAr,
                        ),
                        const SizedBox(width: 16),
                        _Pill(
                          label: lang == 'en' ? 'save' : 'حفظ',
                          primary: true,
                          onTap: _text.trim().isEmpty
                              ? null
                              : () => widget.onSave(_text.trim(), classifyText(_text)),
                          lang: lang, fontAr: widget.fontAr,
                        ),
                      ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _summary(String text, String lang) {
    if (text.trim().isEmpty) {
      return lang == 'en' ? '—' : '—';
    }
    final kind = classifyText(text);
    if (lang == 'en') {
      return switch (kind) {
        NoteKind.work    => 'a thought about work, in motion.',
        NoteKind.goal    => 'a step toward a goal you have been pointing at.',
        NoteKind.reflect => 'a reflection on patience and the cost of hurry.',
        NoteKind.task    => 'something to act on soon.',
        NoteKind.idea    => 'a fresh thread of thought.',
      };
    }
    return switch (kind) {
      NoteKind.work    => 'فكرة عمل، في طور التشكّل.',
      NoteKind.goal    => 'خطوة نحو هدف كنت تشير إليه.',
      NoteKind.reflect => 'تأمّل في الصبر وثمن العجلة.',
      NoteKind.task    => 'شيء يستحقّ الفعل قريبًا.',
      NoteKind.idea    => 'خيط جديد من التفكير.',
    };
  }
}

/// Shown when speech_to_text refuses to initialise (permission denied, no
/// platform engine, simulator). Honest empty state — no fake transcript.
class _UnavailableScreen extends StatelessWidget {
  const _UnavailableScreen({
    required this.lang,
    required this.fontAr,
    required this.onClose,
  });

  final String lang;
  final String fontAr;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              lang: lang,
              variant: TopBarVariant.close,
              onBack: onClose,
              title: lang == 'en' ? 'VOICE' : 'صوت',
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.04),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                            width: 0.5,
                          ),
                        ),
                        child: CustomPaint(painter: _MutedMicPainter()),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        lang == 'en' ? 'speech is unavailable' : 'الصوت غير متاح',
                        textAlign: TextAlign.center,
                        style: AppFonts.body(
                          lang, fontAr,
                          fontSize: 18,
                          fontWeight: FontWeight.w300,
                          color: AppColors.text1,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        lang == 'en'
                            ? 'grant microphone access in system settings, or use the keyboard to write your thought.'
                            : 'افتح صلاحية الميكروفون من إعدادات النظام، أو اكتب فكرتك بلوحة المفاتيح.',
                        textAlign: TextAlign.center,
                        style: AppFonts.body(
                          lang, fontAr,
                          fontSize: 13,
                          fontWeight: FontWeight.w300,
                          color: AppColors.text3,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              child: _Pill(
                label: lang == 'en' ? 'close' : 'إغلاق',
                onTap: onClose,
                lang: lang, fontAr: fontAr,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MutedMicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2, cy = size.height / 2;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 5, cy - 10, 10, 14),
      const Radius.circular(5),
    );
    canvas.drawRRect(body, stroke);
    canvas.drawLine(Offset(cx - 12, cy - 12), Offset(cx + 12, cy + 12), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _StreamingText extends StatefulWidget {
  const _StreamingText({
    required this.text,
    required this.showCaret,
    required this.lang,
    required this.fontAr,
  });

  final String text;
  final bool showCaret;
  final String lang;
  final String fontAr;

  @override
  State<_StreamingText> createState() => _StreamingTextState();
}

class _StreamingTextState extends State<_StreamingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: widget.text),
          if (widget.showCaret)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) {
                  final v = _c.value;
                  final opacity = v < 0.5 ? 1.0 : 0.2;
                  return Container(
                    width: 2,
                    height: 18,
                    margin: const EdgeInsetsDirectional.only(start: 4),
                    color: Colors.white.withValues(alpha: 0.7 * opacity),
                  );
                },
              ),
            ),
        ],
      ),
      style: AppFonts.body(
        widget.lang, widget.fontAr,
        fontSize: 18,
        height: 1.7,
        fontWeight: FontWeight.w300,
        color: AppColors.text1,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.lang,
    required this.fontAr,
    this.primary = false,
    this.onTap,
  });

  final String label;
  final String lang;
  final String fontAr;
  final bool primary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: disabled ? 0.4 : 1,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: primary ? 28 : 22, vertical: 12),
          decoration: BoxDecoration(
            color: primary ? Colors.white.withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(999),
            border: primary
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5),
          ),
          child: Text(
            label,
            style: AppFonts.body(
              lang, fontAr,
              fontSize: 13,
              fontWeight: primary ? FontWeight.w500 : FontWeight.w400,
              color: primary ? Colors.black : AppColors.text2,
            ),
          ),
        ),
      ),
    );
  }
}
