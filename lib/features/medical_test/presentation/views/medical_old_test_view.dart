import 'package:flutter/material.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_old_test_body.dart';

class MedicalOldTestView extends StatelessWidget {
  const MedicalOldTestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "أضف تحليلا  سابقا ",
      ),
      body: MedicalOldTestBody() ,
    );
  }
}