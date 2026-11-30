import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_password_field.dart';

class PharmacySignupFields extends StatefulWidget {
  const PharmacySignupFields({super.key});

  @override
  State<PharmacySignupFields> createState() => _PharmacySignupFieldsState();
}

class _PharmacySignupFieldsState extends State<PharmacySignupFields> {
  final ValueNotifier<bool> isObscure = ValueNotifier(true);
  @override
  void dispose() {
    isObscure.dispose();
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
            label: AppText.pharmacyName,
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
            label: AppText.contactNumber,
            hintText: AppText.enterContactNumber,
            keyboardType: TextInputType.phone,
          ),
          const LabelTextFormField(
            label: AppText.address,
            hintText: AppText.enterAddress,
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ],
      ),
    );
  }
}
