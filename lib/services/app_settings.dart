import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { id, en }

enum AppThemeMode { system, light, dark }

class AppSettings extends ChangeNotifier {
  AppSettings([
    this._language = AppLanguage.id,
    this._themeMode = AppThemeMode.light,
    this._notificationsEnabled = true,
  ]);

  AppLanguage _language;
  AppThemeMode _themeMode;
  bool _notificationsEnabled;

  static const String _languageKey = 'app_language';

  // default bahasa Indonesia kalau belum ada pilihan atau gagal baca
  static Future<AppLanguage> loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_languageKey) == AppLanguage.en.name
          ? AppLanguage.en
          : AppLanguage.id;
    } catch (_) {
      return AppLanguage.id;
    }
  }

  Future<void> _saveLanguage(AppLanguage value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, value.name);
    } catch (_) {
      // abaikan, pilihan cuma berlaku sampai app ditutup
    }
  }

  AppLanguage get language => _language;

  AppThemeMode get themeMode => _themeMode;

  bool get notificationsEnabled => _notificationsEnabled;

  void setLanguage(AppLanguage value) {
    if (value == _language) return;

    _language = value;
    notifyListeners();
    _saveLanguage(value);
  }

  void setThemeMode(AppThemeMode value) {
    if (value == _themeMode) return;

    _themeMode = value;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    if (value == _notificationsEnabled) return;

    _notificationsEnabled = value;
    notifyListeners();
  }
}
