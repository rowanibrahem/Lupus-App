import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lupus_app/core/constants/app_constants.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/constants/asset_images.dart';
import 'package:lupus_app/core/shared_widgets/label_dropdown_menu.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_password_field.dart';

class CharitySignupFields extends StatefulWidget {
  const CharitySignupFields({super.key});

  @override
  State<CharitySignupFields> createState() => _CharitySignupFieldsState();
}

class _CharitySignupFieldsState extends State<CharitySignupFields> {
  final ValueNotifier<bool> isObscure = ValueNotifier(true);
  final ValueNotifier<String?> selectedFieldsOfWork = ValueNotifier<String?>(AppConstants.fieldsOfWork.first);

  @override
  void dispose() {
    isObscure.dispose();
    selectedFieldsOfWork.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        spacing: 18,
        children: [
          const LabelTextFormField(
            label: AppText.organizationName,
            hintText: AppText.enterPatientName,
          ),
          const LabelTextFormField(
            label: AppText.phoneNumber,
            hintText: AppText.enterPhoneNumber,
            keyboardType: TextInputType.phone,
            prefixIcon: Icon(Icons.phone_android_outlined),
          ),
          const LabelTextFormField(
            label: AppText.email,
            hintText: AppText.enterEmail,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icon(Icons.email_outlined),
          ),
          AuthPasswordField(isObscure: isObscure),
          const LabelTextFormField(
            label: AppText.address,
            hintText: AppText.enterAddress,
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          const LabelTextFormField(
            label: AppText.contactNumber,
            hintText: AppText.enterContactNumber,
            keyboardType: TextInputType.phone,
          ),
          ValueListenableBuilder<String?>(
            valueListenable: selectedFieldsOfWork,
            builder: (context, value, _) {
              return LabelDropdownMenu<String>(
                label: AppText.fieldOfWork,
                initialSelection: value,
                onSelected: (newValue) => selectedFieldsOfWork.value = newValue,
                dropdownMenuEntries: AppConstants.fieldsOfWork.map((type) => DropdownMenuEntry(value: type, label: type)).toList(),
              );
            },
          ),
          LabelTextFormField(
            label: AppText.addLink,
            hintText: AppText.websiteOrFacebookLink,
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12),
              child: SvgPicture.asset(AssetImages.copyLink),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
