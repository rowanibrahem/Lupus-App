import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';

class SymptomLogCard extends StatelessWidget {
  final SymptomLogModel log;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SymptomLogCard({
    super.key,
    required this.log,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sevColor = SymptomSeverityStyle.color(log.severity, context);
    final sevBg = SymptomSeverityStyle.bgColor(log.severity, context);
    final symptomLabels = log.allSymptomLabels(l10n);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: log.isFlare
                ? sevColor.withValues(alpha: 0.35)
                : AppColors.subtleBorder(context),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Leading icon badge
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    log.primaryIcon,
                    color: sevColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                // Main details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              log.primaryTitle(l10n),
                              style: Styles.text14BlackW700(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: sevBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${log.severity}/5 • ${SymptomSeverityStyle.label(log.severity, l10n)}',
                              style: TextStyle(
                                fontSize: getResponsiveFontSize(
                                  context,
                                  fontSize: 10,
                                ),
                                fontWeight: FontWeight.w700,
                                color: sevColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: AppColors.textSecondary(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${l10n.formatTime(log.timeOfDay)} • ${l10n.formatShortDate(log.dateTime)}',
                            style: Styles.text11GrayW500(context),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            log.medicationAdherence.icon,
                            size: 13,
                            color: log.medicationAdherence.color(context),
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              log.medicationAdherence.label(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Styles.text10GrayW500(context).copyWith(
                                color: log.medicationAdherence.color(context),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorColor.withValues(alpha: 0.85),
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
            // Extra symptom chips if more than 1
            if (symptomLabels.length > 1) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: symptomLabels.map((label) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.subtleBorder(context),
                      ),
                    ),
                    child: Text(
                      label,
                      style: Styles.text10BlackW500(context),
                    ),
                  );
                }).toList(),
              ),
            ],
            // Notes preview
            if (log.notes != null && log.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                log.notes!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Styles.text12GrayW400(context).copyWith(height: 1.45),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
