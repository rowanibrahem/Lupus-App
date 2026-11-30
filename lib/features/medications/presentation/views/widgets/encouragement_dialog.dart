import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/data/constants/lupus_encouragement_messages.dart';

Future<void> showLupusEncouragementDialog(
  BuildContext context, {
  required LupusEncouragementMessage encouragement,
  required String medicationName,
  required String doseSummary,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final primary = AppColors.primary(dialogContext);
      final l10n = dialogContext.l10n;

      return Dialog(
        backgroundColor: AppColors.surface(dialogContext),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(dialogContext),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: primary.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    color: primary,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(dialogContext),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    encouragement.badge(l10n.isArabic),
                    style: Styles.text11PrimaryW600(dialogContext),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  encouragement.title(l10n.isArabic),
                  textAlign: TextAlign.center,
                  style: Styles.text16BlackW700(dialogContext).copyWith(
                    fontSize: getResponsiveFontSize(dialogContext, fontSize: 18),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  encouragement.message(l10n.isArabic),
                  textAlign: TextAlign.center,
                  style: Styles.textStyle14(dialogContext).copyWith(
                    color: AppColors.textHeading(dialogContext),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface(dialogContext),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.successColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.doseRecordedBanner(medicationName, doseSummary),
                          textAlign: TextAlign.center,
                          style: Styles.text12BlackW700(dialogContext).copyWith(
                            color: AppColors.textHeading(dialogContext),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.thankYouContinuing,
                      style: Styles.text13WhiteW600(dialogContext).copyWith(
                        fontSize:
                            getResponsiveFontSize(dialogContext, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
