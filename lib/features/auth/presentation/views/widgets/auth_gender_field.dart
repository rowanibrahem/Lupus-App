import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/shared_widgets/label_radio_button.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class GenderField extends StatelessWidget {
  const GenderField({
    super.key,
    required this.selectedGender,
  });

  final ValueNotifier<String?> selectedGender;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppText.gender,
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.w600,
            fontSize: 12,
            height: 1.0,
          ),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: selectedGender,
          builder: (_, value, __) {
            return Row(
              children: [
                Expanded(
                  child: LabelRadioButton(
                    label: AppText.male,
                    value: AppText.male,
                    groupValue: value,
                    onChanged: (v) => selectedGender.value = v,
                  ),
                ),
                Expanded(
                  child: LabelRadioButton(
                    label: AppText.female,
                    value: AppText.female,
                    groupValue: value,
                    onChanged: (v) => selectedGender.value = v,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}