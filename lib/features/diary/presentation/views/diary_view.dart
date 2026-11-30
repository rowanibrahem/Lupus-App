import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/shared_widgets/theme_toggle_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/diary/presentation/view_models/diary_view_model.dart';
import 'package:lupus_app/features/diary/presentation/views/widgets/diary_body.dart';

class DiaryView extends StatelessWidget {
  const DiaryView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = DiaryViewModel.instance;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.serviceDiary,
        actions: const [ThemeToggleButton()],
      ),
      body: const SafeArea(child: DiaryBody()),
      floatingActionButton: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          if (vm.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.addDiaryEntry),
            backgroundColor: AppColors.primary(context),
            foregroundColor: Colors.white,
            elevation: 4,
            icon: const Icon(Icons.edit_rounded),
            label: Text(l10n.tr('مذكرة جديدة', 'New entry')),
          );
        },
      ),
    );
  }
}
