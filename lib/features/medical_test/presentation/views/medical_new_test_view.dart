import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_new_test_body.dart';

class MedicalNewTestView extends StatelessWidget {
  const MedicalNewTestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: context.l10n.addTestTitle,
      ),
      body: const SafeArea(
        child: MedicalNewTestBody(),
      ),
    );
  }
}
