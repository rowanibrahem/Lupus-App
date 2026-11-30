import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/view_models/symptom_tracker_view_model.dart';

class SymptomCalendarCard extends StatelessWidget {
  final SymptomTrackerViewModel viewModel;

  const SymptomCalendarCard({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final today = normalizeSymptomDate(DateTime.now());
    final selectedDate = viewModel.selectedDate;
    final monthDays = viewModel.displayedMonthDays;
    final leadingEmpty = viewModel.displayedMonthLeadingEmptyCells;
    final headers = l10n.saturdayToFridayHeaders;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.subtleBorder(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Purple month header bar (modernized from Screen 5)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => viewModel.changeDisplayedMonth(-1),
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: Colors.white,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  l10n.formatMonthYear(viewModel.displayedMonth),
                  style: Styles.text16WhiteW700(context).copyWith(
                    fontSize: getResponsiveFontSize(context, fontSize: 15),
                  ),
                ),
                IconButton(
                  onPressed: () => viewModel.changeDisplayedMonth(1),
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
            child: Column(
              children: [
                // Day headers (Sat -> Fri)
                Row(
                  children: headers
                      .map(
                        (h) => Expanded(
                          child: Center(
                            child: Text(
                              h,
                              style: Styles.text12BlackW700(context).copyWith(
                                color: AppColors.textSecondary(context),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                // Month Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: leadingEmpty + monthDays.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    if (index < leadingEmpty) {
                      return const SizedBox.shrink();
                    }
                    final day = monthDays[index - leadingEmpty];
                    final isSelected = day == selectedDate;
                    final isToday = day == today;
                    final maxSev = viewModel.maxSeverityForDate(day);
                    final dotColor = maxSev != null
                        ? SymptomSeverityStyle.color(maxSev, context)
                        : null;

                    return InkWell(
                      onTap: () => viewModel.selectDate(day),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary
                              : isToday
                                  ? primary.withValues(alpha: 0.12)
                                  : AppColors.lavenderCard(context)
                                      .withValues(alpha: isDark ? 0.55 : 0.65),
                          borderRadius: BorderRadius.circular(14),
                          border: isToday && !isSelected
                              ? Border.all(color: primary, width: 1.4)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${day.day}',
                              style: Styles.text12W500(context).copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary(context),
                                fontWeight: isSelected || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: dotColor == null
                                    ? Colors.transparent
                                    : isSelected
                                        ? Colors.white
                                        : dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Legend row
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _LegendItem(
                      color: SymptomSeverityStyle.color(1, context),
                      label: l10n.severityNone,
                    ),
                    _LegendItem(
                      color: SymptomSeverityStyle.color(3, context),
                      label: l10n.severityModerate,
                    ),
                    _LegendItem(
                      color: SymptomSeverityStyle.color(5, context),
                      label: l10n.severityFlare,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Styles.text10GrayW500(context),
        ),
      ],
    );
  }
}
