import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bahasa yang didukung aplikasi.
enum AppLanguage { id, en }

/// Pilihan tema aplikasi.
enum AppThemeMode { system, light, dark }

/// Menyimpan pengaturan aplikasi selama sesi berjalan.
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

  /// Membaca bahasa yang tersimpan. Bahasa Indonesia jika belum pernah
  /// dipilih atau penyimpanan tidak bisa dibaca.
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
      // Abaikan: pilihan hanya berlaku sampai aplikasi ditutup.
    }
  }

  /// Bahasa aplikasi saat ini.
  AppLanguage get language => _language;

  /// Tema aplikasi saat ini.
  AppThemeMode get themeMode => _themeMode;

  /// Status notifikasi aplikasi.
  bool get notificationsEnabled => _notificationsEnabled;

  /// Mengubah bahasa aplikasi.
  void setLanguage(AppLanguage value) {
    if (value == _language) return;

    _language = value;
    notifyListeners();
    _saveLanguage(value);
  }

  /// Mengubah tema aplikasi.
  void setThemeMode(AppThemeMode value) {
    if (value == _themeMode) return;

    _themeMode = value;
    notifyListeners();
  }

  /// Mengaktifkan atau menonaktifkan notifikasi.
  void setNotificationsEnabled(bool value) {
    if (value == _notificationsEnabled) return;

    _notificationsEnabled = value;
    notifyListeners();
  }
}
