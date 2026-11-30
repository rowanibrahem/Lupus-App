import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/theme_toggle_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/view_models/symptom_tracker_view_model.dart';
import 'package:lupus_app/features/symptom_tracker/presentation/views/widgets/symptom_tracker_body.dart';

class SymptomTrackerView extends StatelessWidget {
  const SymptomTrackerView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = SymptomTrackerViewModel.instance;
    final primary = AppColors.primary(context);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.symptomTrackerTitle,
        actions: [
          const ThemeToggleButton(),
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              if (viewModel.isEmpty) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => Navigator.of(context)
                    .pushNamed(Routes.symptomDoctorReport),
                tooltip: l10n.doctorReportTitle,
                icon: Icon(
                  Icons.assignment_outlined,
                  color: AppColors.textPrimary(context),
                  size: 24,
                ),
              );
            },
          ),
        ],
      ),
      body: const SafeArea(
        child: SymptomTrackerBody(),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.addSymptomLog),
            backgroundColor: primary,
            elevation: 4,
            shape: const CircleBorder(),
            child: const Icon(
              Icons.add_rounded,
              color: AppColors.whiteColor,
              size: 28,
            ),
          );
        },
      ),
    );
  }
}
