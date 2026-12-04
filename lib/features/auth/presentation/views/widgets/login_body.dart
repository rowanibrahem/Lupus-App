import 'package:flutter/material.dart';
import 'package:lupus_app/core/auth/user_role.dart';
import 'package:lupus_app/core/auth/user_session_cubit.dart';
import 'package:lupus_app/core/constants/app_text.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_banner.dart';
import 'package:lupus_app/features/auth/presentation/views/widgets/auth_password_field.dart';

class LoginBody extends StatefulWidget {
  const LoginBody({super.key});

  @override
  State<LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<LoginBody> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValueNotifier<bool> isObscure = ValueNotifier(true);
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  UserRole _selectedRole = UserRole.patient;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    isObscure.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (formKey.currentState?.validate() ?? true) {
      UserSessionCubit.loginWithRole(
        context,
        role: _selectedRole,
        email: emailController.text.trim(),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.bottomNavBar,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      child: Form(
        key: formKey,
        child: Column(
          children: [
            const AuthBanner(
              title: AppText.loginButton,
              showBackButton: false,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  LabelTextFormField(
                    controller: emailController,
                    label: AppText.email,
                    hintText: AppText.enterEmail,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: 18),
                  AuthPasswordField(
                    isObscure: isObscure,
                    controller: passwordController,
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(Routes.forgetPassword);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        AppText.forgotPassword,
                        style: Styles.text12W500(context).copyWith(
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'الدخول كـ (مؤقت قبل ربط الـ API)',
                    style: Styles.text12W500(context).copyWith(
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: UserRole.values.map((role) {
                      final isSelected = _selectedRole == role;
                      final primary = AppColors.primary(context);
                      return ChoiceChip(
                        selected: isSelected,
                        avatar: Icon(
                          role.icon,
                          size: 16,
                          color: isSelected ? Colors.white : primary,
                        ),
                        label: Text(
                          role.localizedLabel(context),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary(context),
                          ),
                        ),
                        selectedColor: primary,
                        backgroundColor: AppColors.lavenderCard(context),
                        onSelected: (_) => setState(() => _selectedRole = role),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _handleLogin,
                      child: const Text(AppText.loginButton),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppText.dontHaveAccount,
                        style: Styles.text12W500(context),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed(Routes.users);
                        },
                        child: Text(
                          '${AppText.signUpText} الآن',
                          style: Styles.text12W500(context).copyWith(
                            color: AppColors.primary(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
