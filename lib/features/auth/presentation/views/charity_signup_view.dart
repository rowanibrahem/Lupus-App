import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/auth/user_role.dart';
import 'package:lupus_app/core/auth/user_session_cubit.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/body_view.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/already_have_account_text.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_banner.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/charity_signup_button.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/charity_signup_fields.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class CharitySignupView extends StatefulWidget {
  const CharitySignupView({super.key});

  @override
  State<CharitySignupView> createState() => _CharitySignupViewState();
}

class _CharitySignupViewState extends State<CharitySignupView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  String? _fieldOfWork;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BodyView(
      SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const AuthBanner(title: AppText.organizationSignupTitle),
              const SizedBox(height: 16),
              CharitySignupFields(
                nameController: _nameCtrl,
                phoneController: _phoneCtrl,
                contactController: _contactCtrl,
                addressController: _addressCtrl,
                linkController: _linkCtrl,
                onFieldOfWorkChanged: (v) => _fieldOfWork = v,
              ),
              CharitySignupButton(
                onPressed: () {
                  final phone = _contactCtrl.text.trim().isNotEmpty
                      ? _contactCtrl.text.trim()
                      : _phoneCtrl.text.trim();
                  context.read<CommunitySupportCubit>().registerOrUpdateCommunity(
                        name: _nameCtrl.text.trim(),
                        phone: phone,
                        address: _addressCtrl.text.trim(),
                        link: _linkCtrl.text.trim(),
                        fieldOfWork: _fieldOfWork,
                      );
                  UserSessionCubit.loginWithRole(
                    context,
                    role: UserRole.organization,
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
