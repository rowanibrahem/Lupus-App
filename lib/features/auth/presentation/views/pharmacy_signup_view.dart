import 'package:flutter/material.dart';
import 'package:lupus_app/core/auth/user_role.dart';
import 'package:lupus_app/core/auth/user_session_cubit.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/body_view.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/already_have_account_text.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_banner.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/pharmacy_signup_button.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/pharmacy_signup_fields.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

class PharmacySignupView extends StatefulWidget {
  const PharmacySignupView({super.key});

  @override
  State<PharmacySignupView> createState() => _PharmacySignupViewState();
}

class _PharmacySignupViewState extends State<PharmacySignupView> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BodyView(
      SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Form(
          child: Column(
            children: [
              const AuthBanner(title: AppText.pharmacySignupTitle),
              const SizedBox(height: 16),
              PharmacySignupFields(
                nameController: _nameCtrl,
                phoneController: _phoneCtrl,
                contactController: _contactCtrl,
                addressController: _addressCtrl,
              ),
              const SizedBox(height: 12),
              PharmacySignupButton(
                onPressed: () {
                  final phone = _contactCtrl.text.trim().isNotEmpty
                      ? _contactCtrl.text.trim()
                      : _phoneCtrl.text.trim();
                  PharmacyViewModel.instance.registerOrUpdatePharmacy(
                    name: _nameCtrl.text.trim(),
                    phone: phone,
                    address: _addressCtrl.text.trim(),
                  );
                  UserSessionCubit.loginWithRole(
                    context,
                    role: UserRole.pharmacy,
                    userName: _nameCtrl.text.trim(),
                  );
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    Routes.bottomNavBar,
                    (route) => false,
                  );
                },
              ),
              const AlreadyHaveAccountText(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
