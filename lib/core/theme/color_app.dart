import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryColor = Color(0xFF6518C8);
  static const Color bgColor = Color(0xFF9067E8);

  static const Color textColor = Color(0xFF2C3E5D);
  static const dots = Color(0xFF626F86);
  static const cardColor = Color(0xFFE5E7EB);
  static const secondaryColor = Color(0xFF6B7280);
  static const whiteColor = Color(0xFFFFFFFF);
  static const blackColor = Color(0xFF000000);
  static const grayColor = Color(0xFFACACAC);
  static const lightGrayColor = Color(0xFFEAEAEA);
  static const lighterGrayColor = Color(0xFFD9D9D9);

  static const errorColor = Color(0xFFEB5757);
  // ---
  static const Color navyDark = Color(0xFF0E162A);
  static const Color navyBlue = Color(0xFF0E1E32);
  static const Color deepBlue = Color(0xFF181C39);
  static const Color indigoDark = Color(0xFF2B265A);

  static const Color whiteSoft = Color(0xFFF8FAFC);

  static const Color grayBlue = Color(0xFFAAA7A7);
  static const Color graySoft = Color(0xFF8C9DB5);

  static const Color purple = Color(0xFF8B5CF6);
  static const Color cyan = Color(0xFF06B5D2);
  static const Color tealDark = Color(0xFF0C3C51);

  static List<Color> bgGradient = [Color(0xFF0B1220), Color(0xFF111A2E)];
  static const Color cardBg = Color(0xFFF3F0FA);

  // Semantic status colors
  static const Color successColor = Color(0xFF16A34A);
  static const Color successTextLight = Color(0xFF15803D);
  static const Color successTextDark = Color(0xFF4ADE80);
  static const Color successBgLight = Color(0xFFDCFCE7);
  static const Color successBgDark = Color(0xFF14352A);

  static const Color warningColor = Color(0xFFF59E0B);
  static const Color warningTextLight = Color(0xFFB45309);
  static const Color warningTextDark = Color(0xFFFBBF24);
  static const Color warningBgLight = Color(0xFFFEF3C7);
  static const Color warningBgDark = Color(0xFF3B2B14);

  static const Color errorBgLight = Color(0xFFFEE2E2);
  static const Color errorBgDark = Color(0xFF3E1C24);

  // Theme-aware helpers (Light & Dark)
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color primary(BuildContext context) =>
      isDark(context) ? purple : primaryColor;

  static Color scaffoldBg(BuildContext context) =>
      isDark(context) ? navyBlue : whiteColor;

  static Color surface(BuildContext context) =>
      isDark(context) ? deepBlue : whiteColor;

  static Color softSurface(BuildContext context) =>
      isDark(context) ? indigoDark.withValues(alpha: 0.45) : whiteSoft;

  static Color lavenderCard(BuildContext context) =>
      isDark(context) ? deepBlue : cardBg;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? whiteSoft : blackColor;

  static Color textHeading(BuildContext context) =>
      isDark(context) ? whiteSoft : textColor;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? graySoft : secondaryColor;

  static Color border(BuildContext context) =>
      isDark(context) ? indigoDark : lighterGrayColor;

  static Color subtleBorder(BuildContext context) =>
      isDark(context) ? indigoDark : lightGrayColor;

  static Color successBg(BuildContext context) =>
      isDark(context) ? successBgDark : successBgLight;

  static Color successText(BuildContext context) =>
      isDark(context) ? successTextDark : successTextLight;

  static Color warningBg(BuildContext context) =>
      isDark(context) ? warningBgDark : warningBgLight;

  static Color warningText(BuildContext context) =>
      isDark(context) ? warningTextDark : warningTextLight;

  static Color errorBg(BuildContext context) =>
      isDark(context) ? errorBgDark : errorBgLight;
}
