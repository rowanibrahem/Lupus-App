import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';

class MedicationDoseCard extends StatelessWidget {
  final ScheduledDoseItem dose;
  final VoidCallback onTap;
  final VoidCallback onToggleTaken;

  const MedicationDoseCard({
    super.key,
    required this.dose,
    required this.onTap,
    required this.onToggleTaken,
  });

  @override
  Widget build(BuildContext context) {
    final med = dose.medication;
    final phase = dose.phase;
    final phaseIndex = med.phases.indexOf(phase);
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    Color borderColor = isDark ? AppColors.indigoDark : Colors.transparent;
    if (dose.isOverdue) {
      borderColor = AppColors.warningColor.withValues(alpha: 0.65);
    } else if (dose.isMissed) {
      borderColor = AppColors.errorColor.withValues(alpha: 0.5);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Pill icon box (Right in RTL)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyBlue : AppColors.whiteColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(13),
              child: SvgPicture.asset(
                AssetIcons.medicine,
                colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 12),

            // Medication details (Center)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.name,
                    style: Styles.text14BlackW700(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (med.scientificName != null &&
                      med.scientificName!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '(${med.scientificName})',
                      style: Styles.text12BlackW700(context).copyWith(
                        fontSize: getResponsiveFontSize(context, fontSize: 11),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHeading(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.formatPhaseSummary(
                      phase.quantityCount,
                      phase.quantityUnit,
                      phase.dosage,
                    ),
                    style: Styles.text11GrayW500(context).copyWith(
                      color: AppColors.textSecondary(context),
                      fontSize: getResponsiveFontSize(context, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (phase.mealTiming.isNotEmpty)
                        _SmallTag(
                          label: context.l10n
                              .translateMealTiming(phase.mealTiming),
                          bgColor: isDark
                              ? AppColors.navyBlue
                              : AppColors.whiteColor,
                          textColor: AppColors.textHeading(context),
                        ),
                      if (med.isTapered && phaseIndex != -1)
                        _SmallTag(
                          label: context.l10n.phaseLabel(phaseIndex + 1),
                          bgColor: primary.withValues(alpha: 0.16),
                          textColor: primary,
                        ),
                      if (dose.isMissed)
                        _SmallTag(
                          label: context.l10n.doseMissedBadge,
                          bgColor: AppColors.errorBg(context),
                          textColor: AppColors.errorColor,
                        ),
                      if (dose.isOverdue)
                        _SmallTag(
                          label: context.l10n.doseOverdueBadge,
                          bgColor: AppColors.warningBg(context),
                          textColor: AppColors.warningText(context),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Time & check circle (Left in RTL)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.formatTime(dose.time),
                  style: Styles.text12BlackW700(context).copyWith(
                    color: AppColors.textHeading(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onToggleTaken,
                  child: _DoseStatusIcon(status: dose.status),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DoseStatusIcon extends StatelessWidget {
  final DoseStatus status;

  const _DoseStatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);

    switch (status) {
      case DoseStatus.taken:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppColors.whiteColor,
            size: 18,
          ),
        );
      case DoseStatus.missed:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.errorBg(context),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.errorColor, width: 1.5),
          ),
          child: const Icon(
            Icons.close_rounded,
            color: AppColors.errorColor,
            size: 17,
          ),
        );
      case DoseStatus.overdue:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.warningBg(context),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.warningColor, width: 1.5),
          ),
          child: Icon(
            Icons.notifications_active_rounded,
            color: AppColors.warningText(context),
            size: 16,
          ),
        );
      case DoseStatus.upcoming:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.textSecondary(context).withValues(alpha: 0.6),
              width: 1.6,
            ),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.transparent,
            size: 16,
          ),
        );
    }
  }
}

class _SmallTag extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _SmallTag({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: getResponsiveFontSize(context, fontSize: 10),
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
