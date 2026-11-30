import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';

class MedicationHeaderCard extends StatelessWidget {
  final MedicationViewModel viewModel;

  const MedicationHeaderCard({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final progress = viewModel.currentRangeProgress;
    final percentage = viewModel.currentRangePercentage;
    final isWeek = viewModel.rangeMode == MedicationRangeMode.week;
    final days = isWeek ? viewModel.currentWeekDays : viewModel.currentMonthDays;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 340;
        final bubbleSize = isCompact ? 32.0 : 38.0;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            isCompact ? 12 : 16,
            16,
            isCompact ? 12 : 16,
            18,
          ),
          decoration: BoxDecoration(
            color: AppColors.lavenderCard(context),
            borderRadius: BorderRadius.circular(20),
            border: isDark
                ? Border.all(color: AppColors.indigoDark)
                : null,
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: isDark ? 0.14 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              // Top greeting & progress bar row
              Row(
                children: [
                  Container(
                    width: isCompact ? 40 : 46,
                    height: isCompact ? 40 : 46,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.indigoDark
                          : const Color(0xFFFFE4D6),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.surface(context),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.face_3_rounded,
                      color: primary,
                      size: isCompact ? 24 : 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.greetingMaryam,
                      style: Styles.text14BlackW700(context),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isCompact ? 105 : 132,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            context.l10n.myTreatmentJourney,
                            style: Styles.text10BlackW600(context).copyWith(
                              fontSize: getResponsiveFontSize(
                                context,
                                fontSize: 11,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$percentage%',
                            style: Styles.text10BlackW600(context).copyWith(
                              color: primary,
                              fontSize: getResponsiveFontSize(
                                context,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: isDark
                                  ? AppColors.navyBlue
                                  : AppColors.whiteColor,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Segmented Toggle: هذا الأسبوع / هذا الشهر
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.navyBlue : AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _RangeSegmentButton(
                        label: context.l10n.thisWeek,
                        selected: isWeek,
                        onTap: () =>
                            viewModel.setRangeMode(MedicationRangeMode.week),
                      ),
                    ),
                    Expanded(
                      child: _RangeSegmentButton(
                        label: context.l10n.thisMonth,
                        selected: !isWeek,
                        onTap: () =>
                            viewModel.setRangeMode(MedicationRangeMode.month),
                      ),
                    ),
                  ],
                ),
              ),

              if (!isWeek) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final current = viewModel.selectedDate;
                        viewModel.selectDate(
                          DateTime(current.year, current.month - 1, 1),
                        );
                      },
                      icon: Icon(
                        Icons.chevron_right_rounded,
                        color: primary,
                      ),
                    ),
                    Text(
                      context.l10n.formatMonthYear(viewModel.selectedDate),
                      style: Styles.text12BlackW700(context),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        final current = viewModel.selectedDate;
                        viewModel.selectDate(
                          DateTime(current.year, current.month + 1, 1),
                        );
                      },
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ] else
                const SizedBox(height: 16),

              // Day Strip
              if (isWeek)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: days.map((day) {
                    return _DayBubbleItem(
                      day: day,
                      dayLetter: context.l10n.weekdayShortLabel(day.weekday),
                      bubbleSize: bubbleSize,
                      isSelected: day == viewModel.selectedDate,
                      isToday: day == normalizeDate(DateTime.now()),
                      summary: viewModel.summaryForDay(day),
                      onTap: () => viewModel.selectDate(day),
                    );
                  }).toList(),
                )
              else
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final day = days[index];
                      return _DayBubbleItem(
                        day: day,
                        dayLetter: context.l10n.weekdayShortLabel(day.weekday),
                        bubbleSize: bubbleSize,
                        isSelected: day == viewModel.selectedDate,
                        isToday: day == normalizeDate(DateTime.now()),
                        summary: viewModel.summaryForDay(day),
                        onTap: () => viewModel.selectDate(day),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RangeSegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: getResponsiveFontSize(context, fontSize: 12),
            fontWeight: FontWeight.w600,
            color: selected
                ? AppColors.whiteColor
                : AppColors.textPrimary(context),
          ),
        ),
      ),
    );
  }
}

class _DayBubbleItem extends StatelessWidget {
  final DateTime day;
  final String dayLetter;
  final double bubbleSize;
  final bool isSelected;
  final bool isToday;
  final MedicationDaySummaryStatus summary;
  final VoidCallback onTap;

  const _DayBubbleItem({
    required this.day,
    required this.dayLetter,
    required this.bubbleSize,
    required this.isSelected,
    required this.isToday,
    required this.summary,
    required this.onTap,
  });

  Color? _indicatorColor(BuildContext context) {
    switch (summary) {
      case MedicationDaySummaryStatus.allTaken:
        return AppColors.successColor;
      case MedicationDaySummaryStatus.partial:
      case MedicationDaySummaryStatus.overdue:
        return AppColors.warningColor;
      case MedicationDaySummaryStatus.missed:
        return AppColors.errorColor;
      case MedicationDaySummaryStatus.upcoming:
        return AppColors.primary(context).withValues(alpha: 0.55);
      case MedicationDaySummaryStatus.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = _indicatorColor(context);
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            dayLetter,
            style: Styles.text12BlackW700(context).copyWith(
              color: isSelected ? primary : AppColors.textPrimary(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: bubbleSize,
            height: bubbleSize,
            decoration: BoxDecoration(
              color: isSelected
                  ? primary
                  : (isDark ? AppColors.navyBlue : AppColors.whiteColor),
              shape: BoxShape.circle,
              border: isToday && !isSelected
                  ? Border.all(color: primary, width: 1.5)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: getResponsiveFontSize(context, fontSize: 13),
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? AppColors.whiteColor
                    : AppColors.textSecondary(context),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor ?? Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
