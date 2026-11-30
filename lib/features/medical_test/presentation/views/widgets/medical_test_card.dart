import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';

class MedicalTestCard extends StatelessWidget {
  final MedicalTestModel test;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onMarkCompleted;
  final VoidCallback? onReschedule;

  const MedicalTestCard({
    super.key,
    required this.test,
    required this.onTap,
    required this.onDelete,
    this.onMarkCompleted,
    this.onReschedule,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    final formattedDate = l10n.formatDate(test.date);
    final subtitleText = test.isScheduledTest
        ? '$formattedDate${test.location != null ? ' • ${test.location}' : ''}'
        : '$formattedDate${test.doctorName != null ? ' • ${l10n.doctorPrefix(test.doctorName!)}' : ''}';

    final statusText = l10n.medicalTestStatus(
      isOldTest: test.isOldTest,
      hasResults: test.hasResults,
      isCompleted: test.isCompleted,
      isDueOrPast: test.isDueOrPast,
      fileCount: test.files.length,
    );

    final Color badgeBg;
    final Color badgeFg;
    if (test.hasResults || test.isCompleted) {
      badgeBg = AppColors.successBg(context);
      badgeFg = AppColors.successText(context);
    } else if (test.isDueOrPast) {
      badgeBg = AppColors.warningBg(context);
      badgeFg = AppColors.warningText(context);
    } else {
      badgeBg = primary.withValues(alpha: 0.14);
      badgeFg = primary;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(18),
          border: isDark ? Border.all(color: AppColors.indigoDark) : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Icon box
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.indigoDark : AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: SvgPicture.asset(
                    AssetIcons.tahalil,
                    colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 12),

                // Middle content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        test.testName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Styles.text14BlackW700(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Styles.text11GrayW500(context),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: badgeFg,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // End side: time + delete button
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      test.time != null
                          ? l10n.formatTime(test.time!)
                          : formattedDate,
                      style: Styles.text10BlackW600(context).copyWith(
                        color: AppColors.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.textPrimary(context),
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Due-time quick actions
            if (test.isDueAndPending &&
                (onMarkCompleted != null || onReschedule != null)) ...[
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: primary.withValues(alpha: 0.16),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (onMarkCompleted != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onMarkCompleted,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.successColor,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: AppColors.whiteColor,
                        ),
                        label: Text(
                          l10n.doneUploadResult,
                          style: Styles.text12WhiteW400(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (onMarkCompleted != null && onReschedule != null)
                    const SizedBox(width: 10),
                  if (onReschedule != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onReschedule,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          backgroundColor: AppColors.surface(context),
                          side: BorderSide(color: primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: primary,
                        ),
                        label: Text(
                          l10n.rescheduleAppointment,
                          style: Styles.text12BlackW700(context).copyWith(
                            color: primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
