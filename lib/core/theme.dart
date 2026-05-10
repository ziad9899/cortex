import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// True-black palette with progressive white overlays.
/// Mirrors the original `--surface-*`, `--text-*`, `--hair*` CSS variables.
class AppColors {
  AppColors._();

  static const bg = Color(0xFF000000);

  static final surface1 = Colors.white.withValues(alpha: 0.035);
  static final surface2 = Colors.white.withValues(alpha: 0.06);
  static final surface3 = Colors.white.withValues(alpha: 0.10);

  static final text1 = Colors.white.withValues(alpha: 0.96);
  static final text2 = Colors.white.withValues(alpha: 0.58);
  static final text3 = Colors.white.withValues(alpha: 0.34);
  static final text4 = Colors.white.withValues(alpha: 0.18);

  static final hair = Colors.white.withValues(alpha: 0.08);
  static final hairSoft = Colors.white.withValues(alpha: 0.04);

  static const accent = Color(0xFFFFFFFF);
  static const accentInk = Color(0xFF000000);
}

/// Font helpers. Arabic falls back to a curated set; latin uses IBM Plex Sans;
/// monospace tags / labels use IBM Plex Mono.
class AppFonts {
  AppFonts._();

  static const arDefault = 'IBM Plex Sans Arabic';
  static const arOptions = <String>[
    'IBM Plex Sans Arabic',
    'Tajawal',
    'Readex Pro',
    'Noto Sans Arabic',
  ];

  static TextStyle arabic(String family, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    switch (family) {
      case 'Tajawal':
        return GoogleFonts.tajawal(
          fontSize: fontSize, fontWeight: fontWeight, color: color,
          height: height, letterSpacing: letterSpacing,
        );
      case 'Readex Pro':
        return GoogleFonts.readexPro(
          fontSize: fontSize, fontWeight: fontWeight, color: color,
          height: height, letterSpacing: letterSpacing,
        );
      case 'Noto Sans Arabic':
        return GoogleFonts.notoSansArabic(
          fontSize: fontSize, fontWeight: fontWeight, color: color,
          height: height, letterSpacing: letterSpacing,
        );
      case 'IBM Plex Sans Arabic':
      default:
        return GoogleFonts.ibmPlexSansArabic(
          fontSize: fontSize, fontWeight: fontWeight, color: color,
          height: height, letterSpacing: letterSpacing,
        );
    }
  }

  static TextStyle latin({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.ibmPlexSans(
      fontSize: fontSize, fontWeight: fontWeight, color: color,
      height: height, letterSpacing: letterSpacing,
    );
  }

  static TextStyle mono({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: fontSize, fontWeight: fontWeight ?? FontWeight.w400,
      color: color, letterSpacing: letterSpacing,
    );
  }

  /// Picks the right body font for the current language.
  static TextStyle body(String lang, String arFamily, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      lang == 'en'
          ? latin(
              fontSize: fontSize, fontWeight: fontWeight, color: color,
              height: height, letterSpacing: letterSpacing,
            )
          : arabic(arFamily,
              fontSize: fontSize, fontWeight: fontWeight, color: color,
              height: height, letterSpacing: letterSpacing,
            );
}

class AppDurations {
  AppDurations._();
  static const screenIn = Duration(milliseconds: 320);
  static const fade = Duration(milliseconds: 280);
  static const breathe = Duration(milliseconds: 4000);
  static const ripple = Duration(milliseconds: 2400);
  static const pause = Duration(milliseconds: 900);
}

/// Materialized theme — keeps Scaffold/text defaults dark so untouched widgets
/// still match the system.
ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    primaryColor: AppColors.accent,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF000000),
      primary: Color(0xFFFFFFFF),
    ),
    textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    ),
  );
}
