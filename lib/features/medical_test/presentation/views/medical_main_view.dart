import 'package:flutter/material.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/medical_main_body.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/show_dialog.dart';

class MedicalMainView extends StatelessWidget {
  const MedicalMainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "تحاليلك",
      ),
      body: SafeArea(
        child:
            // if it's emty show empty widget if not show data
            MedicalMainBody(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAddMedicalDialog(context);
        },
        backgroundColor: AppColors.primaryColor,
        shape: CircleBorder(
          side: BorderSide(color: AppColors.primaryColor, width: 2.0),
        ),
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
