import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _themeModeKey = 'app_theme_mode';
  static const String _languageCodeKey = 'app_language_code';
  static const String _medicationsKey = 'my_medications_list_v1';
  static const String _doseLogsKey = 'my_medications_dose_logs_v1';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Theme Mode
  ThemeMode getSavedThemeMode() {
    final value = _prefs?.getString(_themeModeKey);
    if (value == 'dark') return ThemeMode.dark;
    return ThemeMode.light;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await init();
    await _prefs?.setString(
      _themeModeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  // Language / Locale
  Locale getSavedLocale() {
    final code = _prefs?.getString(_languageCodeKey);
    if (code == 'en') return const Locale('en');
    return const Locale('ar');
  }

  Future<void> saveLocale(Locale locale) async {
    await init();
    await _prefs?.setString(_languageCodeKey, locale.languageCode);
  }

  // Medications JSON
  String? getMedicationsJson() => _prefs?.getString(_medicationsKey);

  Future<void> saveMedicationsJson(String jsonString) async {
    await init();
    await _prefs?.setString(_medicationsKey, jsonString);
  }

  // Dose Logs JSON
  String? getDoseLogsJson() => _prefs?.getString(_doseLogsKey);

  Future<void> saveDoseLogsJson(String jsonString) async {
    await init();
    await _prefs?.setString(_doseLogsKey, jsonString);
  }
}
