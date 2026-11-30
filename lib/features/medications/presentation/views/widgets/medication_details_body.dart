import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/encouragement_dialog.dart';

class MedicationDetailsBody extends StatefulWidget {
  final MedicationModel medication;

  const MedicationDetailsBody({
    super.key,
    required this.medication,
  });

  @override
  State<MedicationDetailsBody> createState() => _MedicationDetailsBodyState();
}

class _MedicationDetailsBodyState extends State<MedicationDetailsBody> {
  late DateTime _displayedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final today = normalizeDate(DateTime.now());
    _selectedDay = today;
    _displayedMonth = DateTime(today.year, today.month, 1);
  }

  Future<void> _toggleDose(ScheduledDoseItem dose) async {
    final viewModel = MedicationViewModel.instance;
    if (dose.isTaken) {
      await viewModel.unmarkDoseTaken(
        medicationId: dose.medication.id,
        date: dose.date,
        timeIndex: dose.timeIndex,
      );
      return;
    }

    final encouragement = await viewModel.markDoseTaken(
      medicationId: dose.medication.id,
      date: dose.date,
      timeIndex: dose.timeIndex,
    );

    if (!mounted) return;
    await showLupusEncouragementDialog(
      context,
      encouragement: encouragement,
      medicationName: dose.medication.name,
      doseSummary: context.l10n.formatPhaseSummary(
        dose.phase.quantityCount,
        dose.phase.quantityUnit,
        dose.phase.dosage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = MedicationViewModel.instance;
    final med = widget.medication;
    final today = normalizeDate(DateTime.now());
    final activePhase = med.currentOrLatestPhase;
    final isCompleted = med.isCompletedAsOf(today);
    final stats = viewModel.adherenceStatsForMedication(med.id);
    final totalDays = med.totalTreatmentDays;
    final elapsedDays = med.elapsedDaysAsOf(today);
    final courseProgress = totalDays != null && totalDays > 0
        ? (elapsedDays / totalDays).clamp(0.0, 1.0)
        : null;

    final selectedDayDoses =
        viewModel.dosesForMedicationOnDate(med.id, _selectedDay);
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
        final horizontalPad = isTablet ? 28.0 : 16.0;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                10,
                horizontalPad,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1) Medication Overview Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(20),
                      border: isDark
                          ? Border.all(color: AppColors.indigoDark)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.navyBlue
                                    : AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.all(13),
                              child: SvgPicture.asset(
                                AssetIcons.medicine,
                                colorFilter: ColorFilter.mode(
                                  primary,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    med.name,
                                    style: Styles.text16BlackW700(context),
                                  ),
                                  if (med.scientificName != null &&
                                      med.scientificName!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      med.scientificName!,
                                      style: Styles.text12Gray(context),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? AppColors.successBg(context)
                                    : primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isCompleted
                                    ? l10n.courseCompleted
                                    : l10n.activeNow,
                                style: TextStyle(
                                  fontSize: getResponsiveFontSize(
                                    context,
                                    fontSize: 11,
                                  ),
                                  fontWeight: FontWeight.w700,
                                  color: isCompleted
                                      ? AppColors.successText(context)
                                      : AppColors.whiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Key Info Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _InfoPill(
                              icon: Icons.medication_rounded,
                              label: l10n.formatPhaseSummary(
                                activePhase.quantityCount,
                                activePhase.quantityUnit,
                                activePhase.dosage,
                              ),
                            ),
                            _InfoPill(
                              icon: Icons.repeat_rounded,
                              label: l10n.translateFrequency(
                                activePhase.frequency.label,
                              ),
                            ),
                            _InfoPill(
                              icon: Icons.restaurant_rounded,
                              label: l10n.translateMealTiming(
                                activePhase.mealTiming,
                              ),
                            ),
                            _InfoPill(
                              icon: Icons.access_time_rounded,
                              label: activePhase.doseTimes
                                  .map(l10n.formatTime)
                                  .join(' • '),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Start & End Date Row
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.navyBlue
                                : AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _DateMetric(
                                      label: l10n.startDate,
                                      value: l10n.formatDate(med.startDate),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 28,
                                    color: AppColors.subtleBorder(context),
                                  ),
                                  Expanded(
                                    child: _DateMetric(
                                      label: l10n.endDate,
                                      value: med.endDate == null
                                          ? l10n.ongoing
                                          : l10n.formatDate(med.endDate!),
                                    ),
                                  ),
                                ],
                              ),
                              if (courseProgress != null) ...[
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.treatmentProgress,
                                      style: Styles.text11GrayW500(context),
                                    ),
                                    Text(
                                      l10n.daysProgress(
                                        elapsedDays,
                                        totalDays!,
                                      ),
                                      style: Styles.text11PrimaryW600(context),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: courseProgress,
                                    minHeight: 7,
                                    backgroundColor:
                                        AppColors.lavenderCard(context),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      primary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.notifications_active_outlined,
                              size: 16,
                              color: primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.reminderSummary(
                                  med.reminderBeforeMinutes,
                                  med.repeatReminderEveryMinutes,
                                ),
                                style: Styles.text11GrayW500(context).copyWith(
                                  color: AppColors.textHeading(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2) Adherence Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: l10n.taken,
                          value: '${stats.takenCount}',
                          color: AppColors.successText(context),
                          bgColor: AppColors.successBg(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          title: l10n.missed,
                          value: '${stats.missedCount}',
                          color: AppColors.errorColor,
                          bgColor: AppColors.errorBg(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          title: l10n.adherenceRate,
                          value: '${stats.adherencePercentage}%',
                          color: primary,
                          bgColor: AppColors.lavenderCard(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 3) Tapering Phases Timeline
                  if (med.isTapered) ...[
                    Text(
                      l10n.taperingPhases,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 10),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: med.phases.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final phase = med.phases[idx];
                        final isCurrent = phase.containsDate(today);
                        final rangeText = phase.normalizedEnd == null
                            ? '${l10n.from} ${l10n.formatDate(phase.normalizedStart)} • ${l10n.ongoing}'
                            : '${l10n.from} ${l10n.formatDate(phase.normalizedStart)} ${l10n.to} ${l10n.formatDate(phase.normalizedEnd!)}';
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.lavenderCard(context)
                                : AppColors.softSurface(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isCurrent
                                  ? primary
                                  : AppColors.subtleBorder(context),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: isCurrent
                                    ? primary
                                    : AppColors.border(context),
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${l10n.phaseLabel(idx + 1)}: ${l10n.formatPhaseSummary(phase.quantityCount, phase.quantityUnit, phase.dosage)} (${l10n.translateFrequency(phase.frequency.label)})',
                                      style: Styles.text12BlackW700(context),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '$rangeText • ${l10n.translateMealTiming(phase.mealTiming)}',
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              if (isCurrent)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    l10n.currentPhase,
                                    style: const TextStyle(
                                      color: AppColors.whiteColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                  ],

                  // 4) Interactive Adherence Calendar
                  Text(
                    l10n.monthlyAdherenceLog,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.subtleBorder(context),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.2 : 0.04,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _displayedMonth = DateTime(
                                    _displayedMonth.year,
                                    _displayedMonth.month - 1,
                                    1,
                                  );
                                });
                              },
                              icon: Icon(
                                Icons.chevron_right_rounded,
                                color: primary,
                              ),
                            ),
                            Text(
                              context.l10n.formatMonthYear(_displayedMonth),
                              style: Styles.text14BlackW700(context),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _displayedMonth = DateTime(
                                    _displayedMonth.year,
                                    _displayedMonth.month + 1,
                                    1,
                                  );
                                });
                              },
                              icon: Icon(
                                Icons.chevron_left_rounded,
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              children: [
                                Row(
                                  children: context.l10n.saturdayToFridayHeaders
                                      .map(
                                        (d) => Expanded(
                                          child: Center(
                                            child: Text(
                                              d,
                                              style: Styles.text12Gray(context)
                                                  .copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 8),
                                _buildCalendarGrid(context, med.id),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            _LegendItem(
                              color: AppColors.successColor,
                              label: l10n.legendTaken,
                            ),
                            _LegendItem(
                              color: AppColors.errorColor,
                              label: l10n.legendMissed,
                            ),
                            _LegendItem(
                              color: AppColors.warningColor,
                              label: l10n.legendOverdue,
                            ),
                            _LegendItem(
                              color: primary,
                              label: l10n.legendUpcoming,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5) Selected Day Details Card
                  Text(
                    l10n.dayDoseStatusHeader(_selectedDay),
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  if (selectedDayDoses.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.softSurface(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.subtleBorder(context),
                        ),
                      ),
                      child: Text(
                        l10n.noDoseForMedOnDay,
                        style: Styles.text12Gray(context),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: selectedDayDoses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final dose = selectedDayDoses[index];
                        return _SelectedDayDoseCard(
                          dose: dose,
                          onToggle: () => _toggleDose(dose),
                        );
                      },
                    ),

                  if (med.notes != null && med.notes!.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      l10n.notes,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softSurface(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.subtleBorder(context),
                        ),
                      ),
                      child: Text(
                        med.notes!,
                        style: Styles.textStyle14(context).copyWith(
                          color: AppColors.textHeading(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCalendarGrid(BuildContext context, String medicationId) {
    final viewModel = MedicationViewModel.instance;
    final primary = AppColors.primary(context);
    final firstOfMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final leadingBlanks = (firstOfMonth.weekday % 7 + 1) % 7;
    final totalCells = leadingBlanks + daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        if (index < leadingBlanks) {
          return const SizedBox.shrink();
        }
        final dayNum = index - leadingBlanks + 1;
        final day =
            DateTime(_displayedMonth.year, _displayedMonth.month, dayNum);
        final status = viewModel.summaryForMedicationOnDay(medicationId, day);
        final isSelected = day == _selectedDay;

        Color bgColor = Colors.transparent;
        Color textColor = AppColors.textSecondary(context);
        BoxBorder? border;

        switch (status) {
          case MedicationDaySummaryStatus.allTaken:
            bgColor = AppColors.successBg(context);
            textColor = AppColors.successText(context);
          case MedicationDaySummaryStatus.missed:
            bgColor = AppColors.errorBg(context);
            textColor = AppColors.errorColor;
          case MedicationDaySummaryStatus.overdue:
          case MedicationDaySummaryStatus.partial:
            bgColor = AppColors.warningBg(context);
            textColor = AppColors.warningText(context);
          case MedicationDaySummaryStatus.upcoming:
            bgColor = AppColors.lavenderCard(context);
            textColor = primary;
          case MedicationDaySummaryStatus.none:
            bgColor = Colors.transparent;
            textColor = AppColors.textSecondary(context).withValues(alpha: 0.6);
        }

        if (isSelected) {
          border = Border.all(color: primary, width: 2);
        }

        return GestureDetector(
          onTap: () => setState(() => _selectedDay = day),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: border,
            ),
            alignment: Alignment.center,
            child: Text(
              '$dayNum',
              style: TextStyle(
                fontSize: getResponsiveFontSize(context, fontSize: 12),
                fontWeight:
                    status != MedicationDaySummaryStatus.none || isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SelectedDayDoseCard extends StatelessWidget {
  final ScheduledDoseItem dose;
  final VoidCallback onToggle;

  const _SelectedDayDoseCard({
    required this.dose,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final l10n = context.l10n;
    final formattedTime = l10n.formatTime(dose.time);

    Color bg;
    Color accent;
    IconData icon;
    String statusText;

    switch (dose.status) {
      case DoseStatus.taken:
        bg = AppColors.successBg(context);
        accent = AppColors.successText(context);
        icon = Icons.check_circle_rounded;
        final takenTimeStr = dose.takenAt != null
            ? l10n.formatTime(TimeOfDay.fromDateTime(dose.takenAt!))
            : formattedTime;
        statusText = l10n.doseTakenAt(takenTimeStr);
      case DoseStatus.missed:
        bg = AppColors.errorBg(context);
        accent = AppColors.errorColor;
        icon = Icons.cancel_rounded;
        statusText = l10n.doseMissedOnDay;
      case DoseStatus.overdue:
        bg = AppColors.warningBg(context);
        accent = AppColors.warningText(context);
        icon = Icons.notifications_active_rounded;
        statusText = l10n.doseOverdueAt(formattedTime);
      case DoseStatus.upcoming:
        bg = AppColors.lavenderCard(context);
        accent = primary;
        icon = Icons.schedule_rounded;
        statusText = l10n.doseUpcomingAt(formattedTime);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.formatPhaseSummary(dose.phase.quantityCount, dose.phase.quantityUnit, dose.phase.dosage)} • ${l10n.translateMealTiming(dose.phase.mealTiming)}',
                  style: Styles.text12BlackW700(context),
                ),
                const SizedBox(height: 3),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: getResponsiveFontSize(context, fontSize: 11),
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onToggle,
            style: TextButton.styleFrom(
              backgroundColor:
                  dose.isTaken ? AppColors.surface(context) : primary,
              foregroundColor: dose.isTaken ? accent : AppColors.whiteColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              dose.isTaken ? l10n.undo : l10n.markTaken,
              style: TextStyle(
                fontSize: getResponsiveFontSize(context, fontSize: 11),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.navyBlue : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary(context)),
          const SizedBox(width: 5),
          Text(
            label,
            style: Styles.text12BlackW700(context).copyWith(
              fontWeight: FontWeight.w600,
              fontSize: getResponsiveFontSize(context, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateMetric extends StatelessWidget {
  final String label;
  final String value;

  const _DateMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Styles.text11GrayW500(context)),
        const SizedBox(height: 4),
        Text(
          value,
          style: Styles.text12BlackW700(context).copyWith(
            color: AppColors.primary(context),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final Color bgColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: getResponsiveFontSize(context, fontSize: 18),
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: getResponsiveFontSize(context, fontSize: 11),
              fontWeight: FontWeight.w600,
              color: color,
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

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: Styles.text11GrayW500(context)),
      ],
    );
  }
}
