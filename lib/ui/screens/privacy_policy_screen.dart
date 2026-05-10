import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../widgets/top_bar.dart';

/// Static privacy policy. Required by Apple App Store Connect (5.1.1).
/// Lives inside the app so reviewers can find it without an external link.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({
    super.key,
    required this.lang,
    required this.fontAr,
    required this.onBack,
  });

  final String lang;
  final String fontAr;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final isLtr = lang == 'en';
    final sections = lang == 'en' ? _en() : _ar();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            TopBar(
              lang: lang,
              onBack: onBack,
              title: lang == 'en' ? 'PRIVACY' : 'الخصوصية',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                children: [
                  Directionality(
                    textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: isLtr
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        Text(
                          lang == 'en' ? 'Privacy Policy' : 'سياسة الخصوصية',
                          style: AppFonts.body(
                            lang, fontAr,
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: AppColors.text1,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          lang == 'en'
                              ? 'Effective: 2026-05-11'
                              : 'سارية من: ١١ مايو ٢٠٢٦',
                          style: AppFonts.mono(
                            fontSize: 10,
                            color: AppColors.text3,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        for (final s in sections) _Section(
                          title: s.title,
                          body: s.body,
                          lang: lang,
                          fontAr: fontAr,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          lang == 'en'
                              ? 'Contact: alofi9899@gmail.com'
                              : 'للتواصل: alofi9899@gmail.com',
                          style: AppFonts.body(
                            lang, fontAr,
                            fontSize: 12,
                            color: AppColors.text3,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Block {
  const _Block(this.title, this.body);
  final String title;
  final String body;
}

List<_Block> _en() => const [
      _Block(
        'Summary',
        'Cortex is a local-first notebook. We do not collect, transmit, '
        'sell, share, or analyse any personal information. There is no account, '
        'no sign-in, no analytics, no advertising SDK, and no third-party tracker.',
      ),
      _Block(
        'Data we store',
        'Your notes, the categories the app assigns to them, the links the app '
        'computes between them, your chosen interface language, your chosen '
        'Arabic font, and a display name (only if you set one). '
        'All of this is written to private on-device storage allocated by the '
        'operating system to this app, and is removed when you delete the app.',
      ),
      _Block(
        'Microphone',
        'When you open the Voice screen, the app asks the operating system for '
        'permission to use the microphone. Audio is handed to your device\'s '
        'built-in speech recognition engine for the purpose of transcribing '
        'your words into a note. The transcript is stored locally with your '
        'other notes. No audio recording leaves the device, and the app does '
        'not retain raw audio.',
      ),
      _Block(
        'Speech recognition',
        'Speech recognition is performed by Apple\'s on-device Speech '
        'framework (iOS) or the Android speech recognition service. On some '
        'platforms or older devices these services may forward short audio '
        'snippets to the platform vendor (Apple / Google) under their own '
        'privacy policy. The app itself does not.',
      ),
      _Block(
        'Network',
        'On first launch, IBM Plex Sans Arabic, IBM Plex Sans, and IBM Plex '
        'Mono fonts are fetched from Google Fonts and cached locally. After '
        'that, the app makes no further network calls. No telemetry, no logs, '
        'no remote sync.',
      ),
      _Block(
        'Children',
        'The app does not knowingly collect data from anyone. Because no '
        'data is collected, no children\'s data is collected.',
      ),
      _Block(
        'Your rights',
        'You can delete any note from its detail view, clear all notes from '
        'the Profile screen, or uninstall the app — all three remove your '
        'data permanently from the device.',
      ),
      _Block(
        'Changes',
        'If this policy changes, the updated version will appear here and the '
        'effective date will move forward.',
      ),
    ];

List<_Block> _ar() => const [
      _Block(
        'باختصار',
        'Cortex دفتر يعمل محليًا على جهازك. لا نجمع أي بيانات شخصية، لا نرسلها، '
        'لا نبيعها، لا نشاركها، ولا نحلّلها. لا يوجد حساب، لا تسجيل دخول، '
        'لا تحليلات، لا إعلانات، ولا أي أداة تتبّع من طرف ثالث.',
      ),
      _Block(
        'البيانات التي تُحفظ',
        'أفكارك، التصنيف الذي يضيفه التطبيق لكل فكرة، الروابط بين الأفكار، '
        'لغة الواجهة التي اخترتها، الخط العربي المفضّل لديك، واسم العرض '
        '(إن أضفته). كل ذلك يُكتب في التخزين المحلي الخاص بهذا التطبيق على '
        'جهازك، ويُمحى عند حذف التطبيق.',
      ),
      _Block(
        'الميكروفون',
        'عند فتح شاشة الصوت، يطلب التطبيق إذن استخدام الميكروفون من نظام '
        'التشغيل. الصوت يُمرَّر إلى محرّك التعرّف على الكلام المدمج في '
        'جهازك بهدف تحويل كلامك إلى نص يُحفظ مع باقي أفكارك. لا يغادر '
        'الجهاز أي تسجيل صوتي، ولا يحتفظ التطبيق بالصوت الخام.',
      ),
      _Block(
        'التعرّف على الكلام',
        'يتم التعرّف على الكلام عبر إطار العمل المدمج في iOS أو خدمة التعرّف '
        'على الكلام في Android. قد ترسل هذه الخدمات في بعض الأجهزة قصاصات '
        'صوتية قصيرة إلى مزوّد المنصّة (Apple أو Google) وفق سياسة الخصوصية '
        'الخاصة بكل منهما. التطبيق نفسه لا يفعل ذلك.',
      ),
      _Block(
        'الشبكة',
        'عند أوّل تشغيل، يجلب التطبيق خطوط IBM Plex من Google Fonts ويحفظها '
        'محليًا. بعد ذلك لا يُجري أي اتصال شبكي. لا قياس استخدام، لا سجلّات، '
        'ولا مزامنة مع خادم.',
      ),
      _Block(
        'الأطفال',
        'التطبيق لا يجمع بيانات من أي شخص. ولأنه لا يجمع شيئًا، فلا يجمع '
        'بيانات أي طفل.',
      ),
      _Block(
        'حقوقك',
        'تستطيع حذف أي فكرة من شاشة التفاصيل، أو حذف الكل من شاشة الملف '
        'الشخصي، أو إلغاء تثبيت التطبيق — أيٌّ من الثلاثة يمحو بياناتك من '
        'الجهاز نهائيًا.',
      ),
      _Block(
        'التغييرات',
        'في حال تحديث هذه السياسة، تظهر النسخة الجديدة هنا ويتقدّم تاريخ '
        'السريان.',
      ),
    ];

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.lang,
    required this.fontAr,
  });

  final String title;
  final String body;
  final String lang;
  final String fontAr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: lang == 'en'
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          Text(
            lang == 'en' ? title.toUpperCase() : title,
            style: AppFonts.mono(
              fontSize: 10,
              color: AppColors.text3,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: AppFonts.body(
              lang, fontAr,
              fontSize: 14,
              color: AppColors.text2,
              fontWeight: FontWeight.w300,
              height: 1.75,
            ),
            textAlign: lang == 'en' ? TextAlign.left : TextAlign.right,
          ),
        ],
      ),
    );
  }
}
