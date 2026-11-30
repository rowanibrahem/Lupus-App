import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';

void showAddMedicalDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => const AddMedicalDialog(),
  );
}

class AddMedicalDialog extends StatelessWidget {
  const AddMedicalDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 92),
        child: Material(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(24),
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogOptionRow(
                  title: l10n.addOldTest,
                  buttonLabel: l10n.add,
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushNamed(Routes.medicalOldTest);
                  },
                ),
                const SizedBox(height: 18),
                _DialogOptionRow(
                  title: l10n.addNewTest,
                  buttonLabel: l10n.add,
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushNamed(Routes.medicalNewTest);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogOptionRow extends StatelessWidget {
  final String title;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _DialogOptionRow({
    required this.title,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Styles.text14BlackW700(context),
        ),
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary(context),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            minimumSize: const Size(0, 34),
          ),
          child: Text(
            buttonLabel,
            style: Styles.text12WhiteW400(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
