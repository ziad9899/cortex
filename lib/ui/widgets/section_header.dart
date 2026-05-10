import 'package:flutter/material.dart';

import '../../core/theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.label,
    required this.lang,
    this.mono = false,
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 10),
  });

  final String label;
  final String lang;
  final bool mono;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    final style = mono
        ? AppFonts.mono(
            fontSize: 11,
            letterSpacing: 1.6,
            color: AppColors.text3,
            fontWeight: FontWeight.w400,
          )
        : AppFonts.body(
            lang,
            'IBM Plex Sans Arabic',
            fontSize: 11,
            letterSpacing: 1.6,
            color: AppColors.text3,
            fontWeight: FontWeight.w400,
          );

    return Padding(
      padding: padding,
      child: Directionality(
        textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
        child: Align(
          alignment:
              isLtr ? AlignmentDirectional.centerStart : AlignmentDirectional.centerStart,
          child: Text(
            lang == 'en' ? label.toUpperCase() : label,
            style: style,
          ),
        ),
      ),
    );
  }
}

class Hair extends StatelessWidget {
  const Hair({super.key, this.inset = 24});
  final double inset;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Container(height: 0.5, color: AppColors.hair),
    );
  }
}
