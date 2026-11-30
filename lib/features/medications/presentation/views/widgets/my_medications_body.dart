import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/encouragement_dialog.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/medication_dose_card.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/medication_header_card.dart';

class MyMedicationsBody extends StatelessWidget {
  final double bottomPadding;

  const MyMedicationsBody({
    super.key,
    this.bottomPadding = 96,
  });

  Future<void> _handleToggleDose(
    BuildContext context,
    ScheduledDoseItem dose,
  ) async {
    final viewModel = MedicationViewModel.instance;

    if (dose.isTaken) {
      await viewModel.unmarkDoseTaken(
        medicationId: dose.medication.id,
        date: dose.date,
        timeIndex: dose.timeIndex,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.doseUnmarkedSnack(dose.medication.name)),
          backgroundColor: AppColors.secondaryColor,
        ),
      );
      return;
    }

    final encouragement = await viewModel.markDoseTaken(
      medicationId: dose.medication.id,
      date: dose.date,
      timeIndex: dose.timeIndex,
    );

    if (!context.mounted) return;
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
    final primary = AppColors.primary(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isEmpty) {
          return const _EmptyMedicationsView();
        }

        final selectedDate = viewModel.selectedDate;
        final dosesForSelectedDay = viewModel.dosesForDate(selectedDate);
        final overdueToday = viewModel.overdueDosesToday;

        final scheduledMedIds =
            dosesForSelectedDay.map((d) => d.medication.id).toSet();
        final otherMedications = viewModel.medications
            .where((m) => !scheduledMedIds.contains(m.id))
            .toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 650;
            final horizontalPad = isTablet ? 28.0 : 16.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    10,
                    horizontalPad,
                    bottomPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header card
                      MedicationHeaderCard(viewModel: viewModel),
                      const SizedBox(height: 16),

                      // Overdue reminder banner
                      if (overdueToday.isNotEmpty) ...[
                        _OverdueReminderBanner(
                          overdueCount: overdueToday.length,
                          onTap: () => viewModel.selectDate(DateTime.now()),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Section Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.myMedications,
                            style: Styles.text16BlackW700(context),
                          ),
                          Text(
                            _formatSelectedDateTitle(context, selectedDate),
                            style: Styles.text12Gray(context).copyWith(
                              color: primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (dosesForSelectedDay.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softSurface(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.subtleBorder(context),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_available_rounded,
                                color: primary,
                                size: 32,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                context.l10n.noDosesForDay,
                                style: Styles.text14BlackW700(context).copyWith(
                                  color: AppColors.textHeading(context),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.pickAnotherDayOrAdd,
                                style: Styles.text12Gray(context),
                              ),
                            ],
                          ),
                        )
                      else if (isTablet)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dosesForSelectedDay.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 122,
                          ),
                          itemBuilder: (context, index) {
                            final dose = dosesForSelectedDay[index];
                            return MedicationDoseCard(
                              dose: dose,
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  Routes.myMedicationDetails,
                                  arguments: dose.medication.id,
                                );
                              },
                              onToggleTaken: () =>
                                  _handleToggleDose(context, dose),
                            );
                          },
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dosesForSelectedDay.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final dose = dosesForSelectedDay[index];
                            return MedicationDoseCard(
                              dose: dose,
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  Routes.myMedicationDetails,
                                  arguments: dose.medication.id,
                                );
                              },
                              onToggleTaken: () =>
                                  _handleToggleDose(context, dose),
                            );
                          },
                        ),

                      // Other / completed medications
                      if (otherMedications.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Text(
                          context.l10n.otherMedications,
                          style: Styles.text14BlackW700(context).copyWith(
                            color: AppColors.textHeading(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: otherMedications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final med = otherMedications[index];
                            final isCompleted =
                                med.isCompletedAsOf(DateTime.now());
                            final phase = med.currentOrLatestPhase;
                            final l10n = context.l10n;

                            return InkWell(
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  Routes.myMedicationDetails,
                                  arguments: med.id,
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.softSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.subtleBorder(context),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.medication_outlined,
                                      color: primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            med.name,
                                            style:
                                                Styles.text12BlackW700(context),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${l10n.formatPhaseSummary(phase.quantityCount, phase.quantityUnit, phase.dosage)} • ${l10n.formatDate(med.startDate)}${med.endDate != null ? ' - ${l10n.formatDate(med.endDate!)}' : ' (${l10n.ongoing})'}',
                                            style:
                                                Styles.text11GrayW500(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCompleted
                                            ? AppColors.successBg(context)
                                            : AppColors.lavenderCard(context),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        isCompleted
                                            ? l10n.courseCompleted
                                            : l10n.notScheduledToday,
                                        style: TextStyle(
                                          fontSize: getResponsiveFontSize(
                                            context,
                                            fontSize: 10,
                                          ),
                                          fontWeight: FontWeight.w600,
                                          color: isCompleted
                                              ? AppColors.successText(context)
                                              : primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatSelectedDateTitle(BuildContext context, DateTime date) {
    final l10n = context.l10n;
    final today = normalizeDate(DateTime.now());
    if (date == today) return '${l10n.today} • ${l10n.formatShortDate(date)}';
    if (date == today.subtract(const Duration(days: 1))) {
      return '${l10n.yesterday} • ${l10n.formatShortDate(date)}';
    }
    if (date == today.add(const Duration(days: 1))) {
      return '${l10n.tomorrow} • ${l10n.formatShortDate(date)}';
    }
    return l10n.formatDate(date);
  }
}

class _OverdueReminderBanner extends StatelessWidget {
  final int overdueCount;
  final VoidCallback onTap;

  const _OverdueReminderBanner({
    required this.overdueCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final warningText = AppColors.warningText(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.warningBg(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.warningColor.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.notifications_active_rounded,
              color: warningText,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.overdueBannerText(overdueCount),
                style: Styles.text12BlackW700(context).copyWith(
                  color: warningText,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMedicationsView extends StatelessWidget {
  const _EmptyMedicationsView();

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 200,
                child: Image.asset(
                  AssetImages.medicalTest,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.listEmptyTitle,
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.listEmptySubtitle,
                textAlign: TextAlign.center,
                style: Styles.textStyle14(context).copyWith(
                  color: AppColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.addMedication),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    context.l10n.add,
                    style: Styles.text16WhiteW700(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
