import 'package:shared_preferences/shared_preferences.dart';

/// Tiny key/value bag for things that aren't notes: language, font family,
/// onboarding state, and a display name.
class SettingsRepository {
  SettingsRepository(this._prefs);

  static const _kLang = 'dhn.lang';
  static const _kFont = 'dhn.fontAr';
  static const _kOnboarded = 'dhn.onboarded';
  static const _kName = 'dhn.name';
  static const _kDataVersion = 'dhn.dataVersion';

  /// Bumped whenever the storage format changes or stale demo data needs to be
  /// purged from existing installs. Apps with a stored value below the constant
  /// run a migration on next launch.
  static const int currentDataVersion = 3;

  final SharedPreferences _prefs;

  String get lang => _prefs.getString(_kLang) ?? 'ar';
  Future<void> setLang(String v) => _prefs.setString(_kLang, v);

  String get fontAr => _prefs.getString(_kFont) ?? 'IBM Plex Sans Arabic';
  Future<void> setFontAr(String v) => _prefs.setString(_kFont, v);

  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded(bool v) => _prefs.setBool(_kOnboarded, v);

  String get name => _prefs.getString(_kName) ?? '';
  Future<void> setName(String v) => _prefs.setString(_kName, v);

  int get dataVersion => _prefs.getInt(_kDataVersion) ?? 0;
  Future<void> setDataVersion(int v) => _prefs.setInt(_kDataVersion, v);
}
