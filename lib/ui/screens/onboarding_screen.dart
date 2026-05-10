import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../widgets/breathing_dot.dart';

/// One quiet line + one bare input. No logo, no signup, no choices.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.lang,
    required this.fontAr,
    required this.onSubmit,
  });

  final String lang;
  final String fontAr;
  final void Function(String? firstThought) onSubmit;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  bool _shown = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() => _shown = true);
      _fade.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _fade.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _controller.text.trim();
    widget.onSubmit(v.isEmpty ? null : v);
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isLtr = lang == 'en';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Stack(
          children: [
            // wordmark
            Positioned(
              top: 24,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                opacity: _shown ? 1 : 0,
                duration: const Duration(milliseconds: 800),
                child: Center(
                  child: Text(
                    'C O R T E X',
                    style: AppFonts.mono(
                      fontSize: 11,
                      color: AppColors.text3,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 900),
                opacity: _shown ? 1 : 0,
                child: AnimatedSlide(
                  offset: _shown ? Offset.zero : const Offset(0, 0.02),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOut,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const BreathingDot(size: 6),
                        const SizedBox(height: 38),
                        Text(
                          lang == 'en'
                              ? 'write anything on your mind'
                              : 'اكتب أي شيء يدور في بالك',
                          textAlign: TextAlign.center,
                          style: AppFonts.body(
                            lang, widget.fontAr,
                            fontSize: 22,
                            fontWeight: FontWeight.w300,
                            height: 1.55,
                            color: AppColors.text1,
                            letterSpacing: isLtr ? -0.2 : 0,
                          ),
                        ),
                        const SizedBox(height: 38),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Directionality(
                            textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                            child: TextField(
                              controller: _controller,
                              focusNode: _focus,
                              textAlign: TextAlign.center,
                              cursorColor: Colors.white.withValues(alpha: 0.7),
                              cursorWidth: 1.4,
                              onSubmitted: (_) => _submit(),
                              style: AppFonts.body(
                                lang, widget.fontAr,
                                fontSize: 17,
                                fontWeight: FontWeight.w300,
                                color: AppColors.text1,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    width: 0.5,
                                  ),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    width: 0.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 56),
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (_, __) {
                            final has = _controller.text.trim().isNotEmpty;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _submit,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                child: Text(
                                  has
                                      ? (lang == 'en' ? '↵ ENTER' : '↵  أدخل')
                                      : (lang == 'en' ? 'SKIP →' : 'تخطّ  →'),
                                  style: AppFonts.mono(
                                    fontSize: 12,
                                    color: AppColors.text3,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
