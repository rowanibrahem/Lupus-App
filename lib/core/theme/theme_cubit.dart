import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/services/local_storage_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode? initialMode})
      : super(initialMode ?? LocalStorageService.instance.getSavedThemeMode());

  bool get isDarkMode => state == ThemeMode.dark;

  void toggleTheme() {
    setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
  }

  void setThemeMode(ThemeMode mode) {
    if (state == mode) return;
    emit(mode);
    LocalStorageService.instance.saveThemeMode(mode);
  }

  void setLight() => setThemeMode(ThemeMode.light);
  void setDark() => setThemeMode(ThemeMode.dark);
}
