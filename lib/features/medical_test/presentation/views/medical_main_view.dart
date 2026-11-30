import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_main_body.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/show_dialog.dart';

class MedicalMainView extends StatelessWidget {
  const MedicalMainView({super.key});

  void _showRemindersSheet(BuildContext context) {
    final l10n = context.l10n;
    final reminders = MedicalTestViewModel.instance.upcomingReminders;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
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
                      color: AppColors.border(sheetContext),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.testRemindersTitle,
                  style: Styles.text16BlackW700(sheetContext),
                ),
                const SizedBox(height: 12),
                if (reminders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        l10n.noTestReminders,
                        style: Styles.text12Gray(sheetContext),
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: reminders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final test = reminders[index];
                        final timeText = test.time != null
                            ? ' ${l10n.formatTime(test.time!)}'
                            : '';
                        final reminderText = test.reminderBefore != null
                            ? l10n.translateTestReminder(test.reminderBefore!)
                            : '';
                        return ListTile(
                          tileColor: AppColors.lavenderCard(sheetContext),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.primary(sheetContext),
                          ),
                          title: Text(
                            test.testName,
                            style: Styles.text12BlackW700(sheetContext),
                          ),
                          subtitle: Text(
                            '${l10n.formatDate(test.date)}$timeText • $reminderText',
                            style: Styles.text11GrayW500(sheetContext),
                          ),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            Navigator.of(context).pushNamed(
                              Routes.medicalTestDetails,
                              arguments: test.id,
                            );
                          },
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = MedicalTestViewModel.instance;

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.medicalTestsTitle,
        actions: [
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              final hasReminders = viewModel.upcomingReminders.isNotEmpty;
              return IconButton(
                onPressed: () => _showRemindersSheet(context),
                tooltip: l10n.reminders,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary(context),
                      size: 26,
                    ),
                    if (hasReminders)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.primary(context),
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
      body: const SafeArea(
        child: MedicalMainBody(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddMedicalDialog(context),
        backgroundColor: AppColors.primary(context),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add,
          color: AppColors.whiteColor,
          size: 28,
        ),
      ),
    );
  }
}
