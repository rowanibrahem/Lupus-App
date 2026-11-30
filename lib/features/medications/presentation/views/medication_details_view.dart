import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/medication_details_body.dart';

class MedicationDetailsView extends StatelessWidget {
  final String medicationId;

  const MedicationDetailsView({
    super.key,
    required this.medicationId,
  });

  Future<void> _confirmDelete(BuildContext context, String medName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(dialogContext),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          dialogContext.l10n.deleteMedication,
          style: Styles.text16BlackW700(dialogContext),
        ),
        content: Text(
          dialogContext.l10n.deleteConfirmMessage(medName),
          style: Styles.textStyle14(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              dialogContext.l10n.cancel,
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
            child: Text(
              dialogContext.l10n.delete,
              style: Styles.text12WhiteW400(dialogContext),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await MedicationViewModel.instance.deleteMedication(medicationId);
      if (!context.mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = MedicationViewModel.instance;
    final primary = AppColors.primary(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final med = viewModel.getById(medicationId);

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          appBar: CustomAppBar(
            title: context.l10n.medicationDetailsTitle,
            actions: med == null
                ? null
                : [
                    IconButton(
                      tooltip: context.l10n.edit,
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          Routes.addMedication,
                          arguments: med,
                        );
                      },
                      icon: Icon(
                        Icons.edit_outlined,
                        color: primary,
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.delete,
                      onPressed: () => _confirmDelete(context, med.name),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.errorColor,
                      ),
                    ),
                  ],
          ),
          body: SafeArea(
            child: med == null
                ? Center(
                    child: Text(
                      context.l10n.medicationNotFound,
                      style: Styles.textStyle14(context),
                    ),
                  )
                : MedicationDetailsBody(medication: med),
          ),
        );
      },
    );
  }
}
