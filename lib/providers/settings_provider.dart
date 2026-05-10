import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

/// Holds the cross-cutting prefs every screen reads from: language, font, and
/// the user's chosen display name. Writes through to SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repo)
      : _lang = _repo.lang,
        _fontAr = _repo.fontAr,
        _onboarded = _repo.onboarded,
        _name = _repo.name;

  final SettingsRepository _repo;

  String _lang;
  String _fontAr;
  bool _onboarded;
  String _name;

  String get lang => _lang;
  String get fontAr => _fontAr;
  bool get onboarded => _onboarded;
  String get name => _name;
  bool get isArabic => _lang != 'en';

  Future<void> setLang(String v) async {
    if (_lang == v) return;
    _lang = v;
    notifyListeners();
    await _repo.setLang(v);
  }

  Future<void> toggleLang() => setLang(_lang == 'en' ? 'ar' : 'en');

  Future<void> setFontAr(String v) async {
    if (_fontAr == v) return;
    _fontAr = v;
    notifyListeners();
    await _repo.setFontAr(v);
  }

  Future<void> markOnboarded() async {
    if (_onboarded) return;
    _onboarded = true;
    notifyListeners();
    await _repo.setOnboarded(true);
  }

  Future<void> setName(String v) async {
    if (_name == v) return;
    _name = v;
    notifyListeners();
    await _repo.setName(v);
  }
}
