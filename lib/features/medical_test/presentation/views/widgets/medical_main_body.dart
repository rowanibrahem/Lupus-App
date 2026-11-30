import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_test_card.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/reschedule_test_sheet.dart';

class MedicalMainBody extends StatelessWidget {
  const MedicalMainBody({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    String testId,
    String testName,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(dialogContext),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.deleteTestTitle,
          style: Styles.text16BlackW700(dialogContext),
        ),
        content: Text(
          l10n.deleteTestConfirm(testName),
          style: Styles.textStyle14(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              l10n.cancel,
              style: Styles.text12BlackW700(dialogContext).copyWith(
                color: AppColors.textSecondary(dialogContext),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
            ),
            child: Text(l10n.delete, style: Styles.text12WhiteW400(dialogContext)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      MedicalTestViewModel.instance.deleteTest(testId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = MedicalTestViewModel.instance;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isEmpty) {
          return const _EmptyMedicalTestsView();
        }

        final tests = viewModel.filteredTests;

        return Column(
          children: [
            // Filter bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  _FilterChipButton(
                    label: l10n.filterAll,
                    selected: viewModel.selectedFilter == MedicalTestFilter.all,
                    onTap: () => viewModel.setFilter(MedicalTestFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: l10n.filterScheduled,
                    selected:
                        viewModel.selectedFilter == MedicalTestFilter.scheduled,
                    onTap: () =>
                        viewModel.setFilter(MedicalTestFilter.scheduled),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: l10n.filterOld,
                    selected: viewModel.selectedFilter == MedicalTestFilter.old,
                    onTap: () => viewModel.setFilter(MedicalTestFilter.old),
                  ),
                ],
              ),
            ),

            // List or empty filter state
            Expanded(
              child: tests.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noTestsInFilter,
                        style: Styles.textStyle14(context),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: tests.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final test = tests[index];
                        return MedicalTestCard(
                          test: test,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              Routes.medicalTestDetails,
                              arguments: test.id,
                            );
                          },
                          onDelete: () =>
                              _confirmDelete(context, test.id, test.testName),
                          onMarkCompleted: () {
                            viewModel.markTestCompleted(test.id);
                            Navigator.of(context).pushNamed(
                              Routes.medicalTestDetails,
                              arguments: test.id,
                            );
                          },
                          onReschedule: () =>
                              showRescheduleTestSheet(context, test),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyMedicalTestsView extends StatelessWidget {
  const _EmptyMedicalTestsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 240,
              height: 240,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                AssetImages.medicalTest,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.testsEmptyTitle,
              style: Styles.text16BlackW700(context).copyWith(
                color: AppColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.testsEmptySubtitle,
              textAlign: TextAlign.center,
              style: Styles.textStyle14(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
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
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primary : AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(20),
          border: AppColors.isDark(context) && !selected
              ? Border.all(color: AppColors.indigoDark)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected
                ? AppColors.whiteColor
                : AppColors.textSecondary(context),
          ),
        ),
      ),
    );
  }
}
