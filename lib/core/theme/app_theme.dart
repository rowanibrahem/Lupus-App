import 'package:flutter/material.dart';
import 'package:lupus_app/core/theme/color_app.dart';

abstract class AppTheme {
  static final lightTheme = ThemeData(
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: AppColors.whiteColor,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      actionsIconTheme: IconThemeData(color: AppColors.blackColor),
      backgroundColor: AppColors.whiteColor,
      titleTextStyle: TextStyle(
        color: AppColors.blackColor,
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
    ),
    fontFamily: "Changa",
    primaryColor: AppColors.primaryColor,
    textTheme: TextTheme(
      titleSmall: TextStyle(),
    ),
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryColor, // Header background (selected date)
      onPrimary: AppColors.whiteColor, // Header text color
      onSurface: AppColors.blackColor, // Calendar day text color
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 4.0,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      margin: const EdgeInsets.all(10.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), // ← match your BoxDecoration
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primaryColor,
      selectionColor: AppColors.primaryColor..withValues(alpha: 0.3),
      selectionHandleColor: AppColors.primaryColor,
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: TextStyle(
        color: AppColors.grayColor,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 1.0,
        letterSpacing: 0.18,
        textBaseline: TextBaseline.alphabetic,
      ),
      filled: true,
      fillColor: Colors.white,
      prefixIconColor: AppColors.primaryColor,
      suffixIconColor: AppColors.primaryColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primaryColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.grayColor),
        borderRadius: BorderRadius.circular(14),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.errorColor),
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.primaryColor),
        backgroundColor: AppColors.whiteColor,
        foregroundColor: AppColors.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          height: 1.0,
          letterSpacing: 0.16,
        ),
        shadowColor: Color(0x40000000),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        // filled: true,
        // fillColor: AppColors.lightGrayColor,
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.grayBlue),
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.grayBlue),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.grayBlue),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.white),
        elevation: WidgetStatePropertyAll(4),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textStyle: TextStyle(
        color: AppColors.grayColor,
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.0, // line-height: 100%
        letterSpacing: 0,
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStatePropertyAll(AppColors.lighterGrayColor),
      // overlayColor: WidgetStatePropertyAll(AppColors.primaryColor),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    fontFamily: "Changa",
    primaryColor: AppColors.purple,
    scaffoldBackgroundColor: AppColors.navyBlue,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.purple,
      onPrimary: AppColors.whiteSoft,
      secondary: AppColors.cyan,
      onSecondary: AppColors.navyDark,
      surface: AppColors.deepBlue,
      onSurface: AppColors.whiteSoft,
      error: AppColors.errorColor,
      onError: AppColors.whiteSoft,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.deepBlue,
      selectedItemColor: AppColors.purple,
      unselectedItemColor: AppColors.whiteSoft,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navyBlue,
      foregroundColor: AppColors.whiteSoft,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      actionsIconTheme: IconThemeData(color: AppColors.whiteSoft),
      titleTextStyle: TextStyle(
        fontFamily: "Changa",
        color: AppColors.whiteSoft,
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.deepBlue,
      elevation: 4.0,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      margin: const EdgeInsets.all(10.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    dividerColor: AppColors.indigoDark,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.purple,
      selectionColor: AppColors.purple.withValues(alpha: 0.3),
      selectionHandleColor: AppColors.purple,
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(
        color: AppColors.graySoft,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 1.0,
      ),
      labelStyle: const TextStyle(
        color: AppColors.graySoft,
        fontWeight: FontWeight.w500,
      ),
      filled: false,
      prefixIconColor: AppColors.purple,
      suffixIconColor: AppColors.purple,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.indigoDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.indigoDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.purple, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.errorColor),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.purple),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.purple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.purple,
        foregroundColor: AppColors.whiteSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: "Changa",
          fontWeight: FontWeight.w700,
          fontSize: 16,
          height: 1.0,
        ),
      ),
    ),
  );
}
