import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// A quiet "yes / no" prompt. The "yes" branch is white-on-black; "no" is a
/// hairline outline. Hooked into Input + Detail.
class SuggestionRow extends StatelessWidget {
  const SuggestionRow({
    super.key,
    required this.text,
    required this.lang,
    required this.fontAr,
    this.onYes,
    this.onNo,
  });

  final String text;
  final String lang;
  final String fontAr;
  final VoidCallback? onYes;
  final VoidCallback? onNo;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairSoft, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppFonts.body(
                lang, fontAr,
                fontSize: 13,
                color: AppColors.text1,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          _MiniButton(
            label: lang == 'en' ? 'no' : 'لا',
            onTap: onNo,
            lang: lang, fontAr: fontAr,
          ),
          const SizedBox(width: 6),
          _MiniButton(
            label: lang == 'en' ? 'yes' : 'نعم',
            primary: true,
            onTap: onYes,
            lang: lang, fontAr: fontAr,
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: primary ? Colors.white.withValues(alpha: 0.96) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: primary
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.18), width: 0.5),
        ),
        child: Text(
          label,
          style: AppFonts.body(
            lang, fontAr,
            fontSize: 11,
            color: primary ? Colors.black : AppColors.text2,
          ),
        ),
      ),
    );
  }
}
