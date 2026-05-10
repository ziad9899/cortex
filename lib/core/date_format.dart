import 'package:intl/intl.dart';

/// Returns "9:12 PM" / "٩:١٢ م" depending on lang.
String formatTime(DateTime dt, String lang) {
  final locale = lang == 'en' ? 'en_US' : 'ar';
  return DateFormat.jm(locale).format(dt);
}

/// Day bucket: today / yesterday / weekday / date.
/// In Arabic returns "اليوم", "أمس", "الأربعاء", "١٠ مايو" etc.
String formatDayKey(DateTime dt, String lang) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final that = DateTime(dt.year, dt.month, dt.day);
  final diff = today.difference(that).inDays;

  final locale = lang == 'en' ? 'en_US' : 'ar';

  if (diff == 0) return lang == 'en' ? 'TODAY' : 'اليوم';
  if (diff == 1) return lang == 'en' ? 'YESTERDAY' : 'أمس';
  if (diff < 7) {
    final fmt = DateFormat('EEEE', locale).format(dt);
    return lang == 'en' ? fmt.toUpperCase() : fmt;
  }
  return DateFormat.MMMd(locale).format(dt);
}

/// Compact label that includes weekday + time, used by detail headers.
String formatDateLabel(DateTime dt, String lang) {
  final locale = lang == 'en' ? 'en_US' : 'ar';
  final weekday = DateFormat('EEEE', locale).format(dt);
  final time = DateFormat.jm(locale).format(dt);
  if (lang == 'en') return '${weekday.toUpperCase()}, $time';
  return '$weekday، $time';
}

/// Pretty header for the home screen ("WEDNESDAY · MAY 10").
String formatHomeDate(DateTime dt, String lang) {
  final locale = lang == 'en' ? 'en_US' : 'ar';
  final weekday = DateFormat('EEEE', locale).format(dt);
  final monthDay = DateFormat.MMMd(locale).format(dt);
  if (lang == 'en') {
    return '${weekday.toUpperCase()} · ${monthDay.toUpperCase()}';
  }
  return '$weekday · $monthDay';
}
