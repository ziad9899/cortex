import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models/note.dart';
import '../widgets/brand_logos.dart';
import '../widgets/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.notes,
    required this.lang,
    required this.fontAr,
    required this.userName,
    required this.onChangeLang,
    required this.onChangeName,
    required this.onChangeFont,
    required this.onClearAll,
    required this.onOpenPrivacy,
  });

  final List<Note> notes;
  final String lang;
  final String fontAr;
  final String userName;
  final void Function(String) onChangeLang;
  final void Function(String) onChangeName;
  final void Function(String) onChangeFont;
  final VoidCallback onClearAll;
  final VoidCallback onOpenPrivacy;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    final initial = userName.isEmpty
        ? (isLtr ? 'A' : 'أ')
        : userName.characters.first.toUpperCase();

    return Directionality(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 110),
        children: [
          // Brand header: Cortex mark + wordmark, quiet.
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CortexLogoMark(size: 24),
                const SizedBox(width: 10),
                Text(
                  'Cortex',
                  style: AppFonts.latin(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text1,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.hair, width: 0.5),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: AppFonts.body(
                        lang, fontAr,
                        fontSize: 22,
                        fontWeight: FontWeight.w300,
                        color: AppColors.text1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: isLtr
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editName(context),
                        child: Text(
                          userName.isEmpty
                              ? (isLtr ? 'tap to name yourself' : 'انقر لإضافة اسم')
                              : userName,
                          style: AppFonts.body(
                            lang, fontAr,
                            fontSize: 18,
                            fontWeight: FontWeight.w300,
                            color: userName.isEmpty ? AppColors.text3 : AppColors.text1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lang == 'en' ? 'thinking since today' : 'يفكّر منذ اليوم',
                        style: AppFonts.mono(
                          fontSize: 11,
                          color: AppColors.text3,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                _ProseLine(
                  number: notes.length,
                  label: lang == 'en' ? 'notes' : 'فكرة',
                  lang: lang, fontAr: fontAr,
                ),
                _ProseLine(
                  number: notes.where((n) => n.linkedIds.isNotEmpty).length,
                  label: lang == 'en' ? 'connections' : 'علاقة',
                  lang: lang, fontAr: fontAr,
                ),
                _ProseLine(
                  number: _kindCount(notes, NoteKind.reflect),
                  label: lang == 'en' ? 'reflections' : 'تأمّل',
                  lang: lang, fontAr: fontAr,
                ),
              ],
            ),
          ),
          SectionHeader(
            label: lang == 'en' ? 'PREFERENCES' : 'إعدادات',
            lang: lang,
            mono: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _SettingRow(
                  label: lang == 'en' ? 'language' : 'اللغة',
                  value: lang == 'en' ? 'English' : 'العربية',
                  onTap: () => onChangeLang(lang == 'en' ? 'ar' : 'en'),
                  lang: lang, fontAr: fontAr,
                ),
                _SettingRow(
                  label: lang == 'en' ? 'arabic font' : 'الخط العربي',
                  value: fontAr,
                  onTap: () => _pickFont(context),
                  lang: lang, fontAr: fontAr,
                ),
                _SettingRow(
                  label: lang == 'en' ? 'appearance' : 'المظهر',
                  value: lang == 'en' ? 'always dark' : 'داكن دائمًا',
                  lang: lang, fontAr: fontAr,
                ),
                _SettingRow(
                  label: lang == 'en' ? 'storage' : 'التخزين',
                  value: lang == 'en' ? 'on this device' : 'على هذا الجهاز',
                  lang: lang, fontAr: fontAr,
                ),
                _SettingRow(
                  label: lang == 'en' ? 'privacy policy' : 'سياسة الخصوصية',
                  value: lang == 'en' ? 'read' : 'اقرأ',
                  onTap: onOpenPrivacy,
                  lang: lang, fontAr: fontAr,
                ),
                _SettingRow(
                  label: lang == 'en' ? 'clear all notes' : 'حذف كل الأفكار',
                  value: '',
                  destructive: true,
                  onTap: () => _confirmClear(context),
                  lang: lang, fontAr: fontAr,
                ),
              ],
            ),
          ),
          SectionHeader(
            label: lang == 'en' ? 'ABOUT' : 'حول',
            lang: lang,
            mono: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              lang == 'en'
                  ? 'a quiet place for thoughts. nothing leaves this device.'
                  : 'مكانٌ هادئ لأفكارك. لا شيء يغادر هذا الجهاز.',
              style: AppFonts.body(
                lang, fontAr,
                fontSize: 12,
                color: AppColors.text3,
                fontWeight: FontWeight.w300,
                height: 1.7,
              ),
            ),
          ),
          // Platform availability — Apple + Google marks at the size the
          // human eye reads as a footer chip, not as a CTA.
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppleMark(size: 14, color: AppColors.text3),
                const SizedBox(width: 6),
                Text(
                  'iOS',
                  style: AppFonts.latin(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.text3,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(width: 18),
                GoogleMark(size: 14, color: AppColors.text3),
                const SizedBox(width: 6),
                Text(
                  'Android',
                  style: AppFonts.latin(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.text3,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              child: Text(
                'v1.0.0',
                style: AppFonts.mono(
                  fontSize: 10,
                  color: AppColors.text4,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _kindCount(List<Note> notes, NoteKind k) =>
      notes.where((n) => n.kind == k).length;

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: userName);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(
        controller: controller, lang: lang, fontAr: fontAr,
      ),
    );
    if (result != null) onChangeName(result.trim());
  }

  Future<void> _pickFont(BuildContext context) async {
    final fonts = ['IBM Plex Sans Arabic', 'Tajawal', 'Readex Pro', 'Noto Sans Arabic'];
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fonts.map((f) {
              return ListTile(
                title: Text(
                  f,
                  style: AppFonts.arabic(
                    f,
                    fontSize: 16,
                    color: f == fontAr ? AppColors.text1 : AppColors.text2,
                    fontWeight: f == fontAr ? FontWeight.w500 : FontWeight.w300,
                  ),
                ),
                onTap: () => Navigator.of(context).pop(f),
              );
            }).toList(),
          ),
        ),
      ),
    );
    if (picked != null) onChangeFont(picked);
  }

  Future<void> _confirmClear(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => Theme(
        data: ThemeData.dark(),
        child: AlertDialog(
          backgroundColor: const Color(0xFF111111),
          title: Text(
            lang == 'en' ? 'Clear all notes?' : 'حذف كل الأفكار؟',
            style: AppFonts.body(
              lang, fontAr,
              fontSize: 16, color: AppColors.text1,
            ),
          ),
          content: Text(
            lang == 'en'
                ? 'This cannot be undone.'
                : 'لا يمكن التراجع عن هذه العملية.',
            style: AppFonts.body(
              lang, fontAr,
              fontSize: 13, color: AppColors.text2,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                lang == 'en' ? 'cancel' : 'إلغاء',
                style: AppFonts.body(lang, fontAr, color: AppColors.text2),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                lang == 'en' ? 'clear' : 'حذف',
                style: AppFonts.body(lang, fontAr, color: Colors.redAccent),
              ),
            ),
          ],
        ),
      ),
    );
    if (yes == true) onClearAll();
  }
}

class _ProseLine extends StatelessWidget {
  const _ProseLine({
    required this.number,
    required this.label,
    required this.lang,
    required this.fontAr,
  });

  final int number;
  final String label;
  final String lang;
  final String fontAr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.hairSoft, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 50,
            child: Text(
              '$number',
              style: AppFonts.latin(
                fontSize: 28,
                fontWeight: FontWeight.w200,
                color: AppColors.text1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: AppFonts.body(
              lang, fontAr,
              fontSize: 14,
              color: AppColors.text2,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.value,
    required this.lang,
    required this.fontAr,
    this.onTap,
    this.destructive = false,
  });

  final String label;
  final String value;
  final String lang;
  final String fontAr;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.hairSoft, width: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppFonts.body(
                  lang, fontAr,
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  color: destructive ? Colors.redAccent.withValues(alpha: 0.85) : AppColors.text1,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Text(
                value,
                style: AppFonts.body(
                  lang, fontAr,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  color: AppColors.text3,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NameDialog extends StatelessWidget {
  const _NameDialog({
    required this.controller,
    required this.lang,
    required this.fontAr,
  });

  final TextEditingController controller;
  final String lang;
  final String fontAr;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark(),
      child: AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          lang == 'en' ? 'your name' : 'اسمك',
          style: AppFonts.body(lang, fontAr,
              fontSize: 16, color: AppColors.text1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textAlign: lang == 'en' ? TextAlign.left : TextAlign.right,
          textDirection: lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
          style: AppFonts.body(lang, fontAr, fontSize: 16, color: AppColors.text1),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              lang == 'en' ? 'cancel' : 'إلغاء',
              style: AppFonts.body(lang, fontAr, color: AppColors.text2),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(
              lang == 'en' ? 'save' : 'حفظ',
              style: AppFonts.body(lang, fontAr, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
