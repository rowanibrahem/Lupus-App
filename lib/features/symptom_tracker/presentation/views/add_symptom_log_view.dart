import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/theme_toggle_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/widgets/add_symptom_log_body.dart';

class AddSymptomLogView extends StatelessWidget {
  final SymptomLogModel? existingLog;
  final DateTime? initialDate;

  const AddSymptomLogView({
    super.key,
    this.existingLog,
    this.initialDate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = existingLog != null;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: isEditing ? l10n.editSymptomTitle : l10n.logSymptomTitle,
        actions: const [
          ThemeToggleButton(),
        ],
      ),
      body: SafeArea(
        child: AddSymptomLogBody(
          existingLog: existingLog,
          initialDate: initialDate,
        ),
      ),
    );
  }
}
