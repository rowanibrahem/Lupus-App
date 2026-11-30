import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/theme_toggle_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/encouragement_dialog.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/my_medications_body.dart';

class MyMedicationsView extends StatelessWidget {
  final bool showBackButton;

  const MyMedicationsView({
    super.key,
    this.showBackButton = true,
  });

  void _showRemindersSheet(BuildContext context) {
    final viewModel = MedicationViewModel.instance;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final reminders = viewModel.todayActiveReminders;
            final primary = AppColors.primary(context);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.todayRemindersTitle,
                      style: Styles.text16BlackW700(context),
                    ),
                    const SizedBox(height: 12),
                    if (reminders.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            viewModel.isEmpty
                                ? context.l10n.noRemindersEmpty
                                : context.l10n.allDosesTakenToday,
                            style: Styles.text12Gray(context),
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 320),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: reminders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final dose = reminders[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: dose.isOverdue
                                    ? AppColors.warningBg(context)
                                    : AppColors.lavenderCard(context),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    dose.isOverdue
                                        ? Icons.notifications_active_rounded
                                        : Icons.access_time_rounded,
                                    color: dose.isOverdue
                                        ? AppColors.warningText(context)
                                        : primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          dose.medication.name,
                                          style: Styles.text12BlackW700(context),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${context.l10n.formatTime(dose.time)} • ${context.l10n.formatPhaseSummary(dose.phase.quantityCount, dose.phase.quantityUnit, dose.phase.dosage)}',
                                          style: Styles.text11GrayW500(context),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final encouragement =
                                          await viewModel.markDoseTaken(
                                        medicationId: dose.medication.id,
                                        date: dose.date,
                                        timeIndex: dose.timeIndex,
                                      );
                                      if (!context.mounted) return;
                                      final summary =
                                          context.l10n.formatPhaseSummary(
                                        dose.phase.quantityCount,
                                        dose.phase.quantityUnit,
                                        dose.phase.dosage,
                                      );
                                      Navigator.pop(sheetContext);
                                      await showLupusEncouragementDialog(
                                        context,
                                        encouragement: encouragement,
                                        medicationName: dose.medication.name,
                                        doseSummary: summary,
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: primary,
                                      foregroundColor: AppColors.whiteColor,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Text(
                                      context.l10n.markTakenShort,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = MedicationViewModel.instance;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: context.l10n.myMedications,
        leading: showBackButton ? null : const SizedBox.shrink(),
        actions: [
          const ThemeToggleButton(),
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              final hasAlerts = viewModel.todayActiveReminders.isNotEmpty;
              return IconButton(
                onPressed: () => _showRemindersSheet(context),
                tooltip: context.l10n.reminders,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary(context),
                      size: 26,
                    ),
                    if (hasAlerts)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: MyMedicationsBody(
          bottomPadding: showBackButton ? 96 : 120,
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: EdgeInsets.only(bottom: showBackButton ? 0 : 62),
            child: FloatingActionButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(Routes.addMedication),
              backgroundColor: primary,
              elevation: 4,
              shape: const CircleBorder(),
              child: const Icon(
                Icons.add,
                color: AppColors.whiteColor,
                size: 28,
              ),
            ),
          );
        },
      ),
    );
  }
}
