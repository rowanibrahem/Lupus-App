import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_test_details_body.dart';

class MedicalTestDetailsView extends StatelessWidget {
  final String testId;

  const MedicalTestDetailsView({
    super.key,
    required this.testId,
  });

  Future<void> _confirmDelete(BuildContext context, String testName) async {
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

    if (confirmed == true && context.mounted) {
      MedicalTestViewModel.instance.deleteTest(testId);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = MedicalTestViewModel.instance;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final test = viewModel.getById(testId);

        return Scaffold(
          backgroundColor: AppColors.isDark(context)
              ? AppColors.navyBlue
              : AppColors.whiteSoft,
          appBar: CustomAppBar(
            title: l10n.testDetailsTitle,
            actions: [
              if (test != null)
                IconButton(
                  onPressed: () => _confirmDelete(context, test.testName),
                  tooltip: l10n.deleteTestTitle,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorColor,
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: test == null
                ? Center(
                    child: Text(
                      l10n.testNotFound,
                      style: Styles.textStyle14(context),
                    ),
                  )
                : MedicalTestDetailsBody(test: test),
          ),
        );
      },
    );
  }
}
