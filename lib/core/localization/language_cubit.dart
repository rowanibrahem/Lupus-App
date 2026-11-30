import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit({Locale initialLocale = const Locale('ar')})
      : super(initialLocale) {
    Intl.defaultLocale = initialLocale.languageCode;
  }

  bool get isArabic => state.languageCode == 'ar';
  bool get isEnglish => state.languageCode == 'en';

  void setLocale(Locale locale) {
    if (state.languageCode == locale.languageCode) return;
    Intl.defaultLocale = locale.languageCode;
    emit(locale);
  }

  void setArabic() => setLocale(const Locale('ar'));

  void setEnglish() => setLocale(const Locale('en'));

  void toggleLanguage() {
    setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }
}
