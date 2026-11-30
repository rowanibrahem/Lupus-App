import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/psychological_support/data/models/support_models.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class VolunteerView extends StatefulWidget {
  const VolunteerView({super.key});

  @override
  State<VolunteerView> createState() => _VolunteerViewState();
}

class _VolunteerViewState extends State<VolunteerView> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  int _selectedRole = 0; // 0: Supportive Therapist, 1: Audio Creator

  @override
  void dispose() {
    _bioController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final role = _selectedRole == 0
        ? VolunteerRole.therapist
        : VolunteerRole.audioCreator;
    context.read<PsychologicalSupportCubit>().registerVolunteer(role);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.volunteerSubmittedSnack),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushReplacementNamed(
      context,
      role == VolunteerRole.therapist
          ? Routes.addTherapySession
          : Routes.addVoiceSession,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.volunteerBannerTitle),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding, vertical: 14),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderCard(context),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        l10n.volunteerWelcome,
                        style: Styles.text12BlackW700(context).copyWith(
                          color: primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    l10n.contributionTypeLabel,
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 10),
                  _RoleCard(
                    title: l10n.supportiveTherapistTitle,
                    subtitle: l10n.supportiveTherapistSub,
                    icon: Icons.psychology_outlined,
                    selected: _selectedRole == 0,
                    onTap: () => setState(() => _selectedRole = 0),
                  ),
                  const SizedBox(height: 10),
                  _RoleCard(
                    title: l10n.audioCreatorTitle,
                    subtitle: l10n.audioCreatorSub,
                    icon: Icons.mic_none_rounded,
                    selected: _selectedRole == 1,
                    onTap: () => setState(() => _selectedRole = 1),
                  ),

                  const SizedBox(height: 20),
                  Text(l10n.aboutYouLabel,
                      style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 4,
                    validator: l10n.requiredValidator,
                    decoration: InputDecoration(
                      hintText: l10n.aboutYouHint,
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(l10n.phoneLabel, style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: l10n.requiredValidator,
                    decoration: InputDecoration(
                      hintText: l10n.phoneHint,
                      prefixIcon: const Icon(Icons.phone_android_rounded),
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(l10n.emailLabel, style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: l10n.requiredValidator,
                    decoration: InputDecoration(
                      hintText: l10n.emailHint,
                      prefixIcon: const Icon(Icons.email_outlined),
                      filled: true,
                      fillColor: AppColors.softSurface(context),
                    ),
                  ),

                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        l10n.submitApplicationBtn,
                        style: Styles.text13WhiteW600(context).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? primary
                : AppColors.border(context).withValues(alpha: 0.45),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: selected ? 0.2 : 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Styles.text14BlackW700(context)),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Styles.text11GrayW500(context).copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? primary : AppColors.textSecondary(context),
            ),
          ],
        ),
      ),
    );
  }
}
