import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';

class TestCalendarPicker extends StatefulWidget {
  final DateTime selectedDate;
  final String selectedRecurrence;
  final List<String> recurrenceOptions;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<String> onRecurrenceChanged;

  const TestCalendarPicker({
    super.key,
    required this.selectedDate,
    required this.selectedRecurrence,
    required this.recurrenceOptions,
    required this.onDateChanged,
    required this.onRecurrenceChanged,
  });

  @override
  State<TestCalendarPicker> createState() => _TestCalendarPickerState();
}

class _TestCalendarPickerState extends State<TestCalendarPicker> {
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  int _daysInMonth(DateTime month) {
    return DateTime(month.year, month.month + 1, 0).day;
  }

  /// Saturday = 0, Sunday = 1, ..., Friday = 6
  int _leadingEmptyCells(DateTime month) {
    final weekday = DateTime(month.year, month.month, 1).weekday;
    if (weekday == DateTime.saturday) return 0;
    if (weekday == DateTime.sunday) return 1;
    return weekday + 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final daysCount = _daysInMonth(_displayedMonth);
    final leadingEmpty = _leadingEmptyCells(_displayedMonth);
    final totalCells = leadingEmpty + daysCount;
    final monthLabel = l10n.formatMonthYear(_displayedMonth);
    final weekDays = l10n.saturdayToFridayHeaders;

    return Container(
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
          // Purple recurrence dropdown header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.selectedRecurrence,
                isExpanded: true,
                dropdownColor: primary,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.whiteColor,
                ),
                alignment: Alignment.center,
                style: Styles.text13WhiteW600(context),
                items: widget.recurrenceOptions
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item,
                        child: Center(
                          child: Text(
                            l10n.translateRecurrence(item),
                            style: Styles.text13WhiteW600(context),
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    widget.onRecurrenceChanged(value);
                  }
                },
              ),
            ),
          ),

          // Month navigation bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => _changeMonth(-1),
                  icon: Icon(
                    l10n.isArabic
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                    color: primary,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  monthLabel,
                  style: Styles.text12BlackW700(context),
                ),
                IconButton(
                  onPressed: () => _changeMonth(1),
                  icon: Icon(
                    l10n.isArabic
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: primary,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

          // Weekday headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: weekDays
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: Styles.text12BlackW700(context),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // Calendar days grid
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                if (index < leadingEmpty) {
                  return const SizedBox.shrink();
                }

                final dayNumber = index - leadingEmpty + 1;
                final cellDate = DateTime(
                  _displayedMonth.year,
                  _displayedMonth.month,
                  dayNumber,
                );
                final isSelected =
                    widget.selectedDate.year == cellDate.year &&
                        widget.selectedDate.month == cellDate.month &&
                        widget.selectedDate.day == cellDate.day;

                return GestureDetector(
                  onTap: () => widget.onDateChanged(cellDate),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primary
                          : (isDark
                              ? AppColors.indigoDark.withValues(alpha: 0.6)
                              : AppColors.whiteColor),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$dayNumber',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppColors.whiteColor
                            : AppColors.textSecondary(context),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
