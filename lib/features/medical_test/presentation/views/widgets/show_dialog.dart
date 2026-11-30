import 'package:flutter/material.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_new_test_view.dart';
import 'package:lupus_app/features/medical_test/presentation/views/medical_old_test_view.dart';

void showAddMedicalDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const AddMedicalDialog(),
  );
}

class AddMedicalDialog extends StatelessWidget {
  const AddMedicalDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogOptionRow(
              title: 'إضافة تحليل قديم',
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MedicalOldTestView(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _DialogOptionRow(
              title: 'إضافة تحليل جديد',
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MedicalNewTestView(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogOptionRow extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const _DialogOptionRow({
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          ),
          child: Text(
            'إضافة',
            style: Styles.text12WhiteW400(context),
          ),
        ),
        Text(
          title,
          style: Styles.text10BlackW600(context),
        ),
      ],
    );
  }
}