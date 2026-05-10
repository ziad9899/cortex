import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/speech/speech_service.dart';
import 'core/theme.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/shell.dart';
import 'ui/widgets/phone_frame.dart';

/// Root widget. Stateful so the font-loading Future is computed exactly once
/// and survives Provider rebuilds — without this, every rebuild would
/// re-instantiate the Future and the FutureBuilder would flicker.
class CortexApp extends StatefulWidget {
  const CortexApp({super.key, required this.speech});

  final SpeechService speech;

  @override
  State<CortexApp> createState() => _CortexAppState();
}

class _CortexAppState extends State<CortexApp> {
  late final Future<void> _fontsReady = _loadFonts();

  /// Pre-fetches every weight the UI actually uses. We don't `await` in main()
  /// because on Flutter Web + CanvasKit, simply awaiting before `runApp` isn't
  /// enough to guarantee the shaper has the fonts ready for the first frame.
  /// Gating the entire widget tree on this Future is the canonical fix
  /// recommended by the google_fonts maintainers.
  Future<void> _loadFonts() async {
    try {
      await GoogleFonts.pendingFonts([
        GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w200),
        GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w300),
        GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w400),
        GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w500),
        GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w600),
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w300),
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w400),
        GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w500),
        GoogleFonts.ibmPlexMono(fontWeight: FontWeight.w300),
        GoogleFonts.ibmPlexMono(fontWeight: FontWeight.w400),
        GoogleFonts.ibmPlexMono(fontWeight: FontWeight.w500),
      ]).timeout(const Duration(seconds: 5));
    } catch (_) {
      // Network unreachable / blocked. We accept the system fallback rather
      // than hold the user behind a black screen forever.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _fontsReady,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          // Quiet black canvas. No text, no widgets that could later flicker
          // when the real font shows up. Lifespan: usually under a second.
          return const _LoadingShell();
        }
        return Consumer<SettingsProvider>(
          builder: (context, settings, _) {
            final isArabic = settings.lang != 'en';
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(),
              locale: isArabic ? const Locale('ar') : const Locale('en'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              builder: (context, child) {
                return Directionality(
                  textDirection:
                      isArabic ? TextDirection.rtl : TextDirection.ltr,
                  child: PhoneStage(child: child!),
                );
              },
              home: _Root(speech: widget.speech),
            );
          },
        );
      },
    );
  }
}

/// Pre-paint placeholder. Pure colour, no glyphs — guarantees that text
/// only appears on the first frame where IBM Plex is genuinely ready.
class _LoadingShell extends StatelessWidget {
  const _LoadingShell();

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(color: AppColors.bg),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root({required this.speech});
  final SpeechService speech;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    if (!settings.onboarded) {
      return OnboardingScreen(
        lang: settings.lang,
        fontAr: settings.fontAr,
        onSubmit: (firstThought) async {
          if (firstThought != null && firstThought.isNotEmpty) {
            await context.read<NotesProvider>().add(firstThought);
          }
          await settings.markOnboarded();
        },
      );
    }
    return AppShell(speech: speech);
  }
}
