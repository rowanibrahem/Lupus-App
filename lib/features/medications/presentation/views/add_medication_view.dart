import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/views/widgets/add_medication_body.dart';

class AddMedicationView extends StatelessWidget {
  final MedicationModel? existingMedication;

  const AddMedicationView({
    super.key,
    this.existingMedication,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: existingMedication == null
            ? context.l10n.addDosesTitle
            : context.l10n.editMedicationTitle,
      ),
      body: SafeArea(
        child: AddMedicationBody(existingMedication: existingMedication),
      ),
    );
  }
}
