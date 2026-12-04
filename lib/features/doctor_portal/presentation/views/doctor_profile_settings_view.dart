import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/auth/user_role.dart';
import 'package:lupus_app/core/auth/user_session_cubit.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/localization/language_cubit.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/theme/theme_cubit.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/widgets/doctor_pricing_schedule_sheet.dart';

class DoctorProfileSettingsView extends StatelessWidget {
  const DoctorProfileSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('حسابي والإعدادات', 'Profile & Settings')),
        actions: [
          IconButton(
            tooltip: l10n.tr('تعديل البيانات', 'Edit Profile'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditProfileSheet(context),
          ),
        ],
      ),
      body: BlocBuilder<DoctorPortalCubit, DoctorPortalState>(
        builder: (context, state) {
          final profile = state.profile;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              // Profile Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      isDark ? Border.all(color: AppColors.indigoDark) : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: primary.withValues(alpha: 0.15),
                          child: Icon(
                            Icons.medical_services_rounded,
                            color: primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name,
                                style: Styles.text16BlackW700(context),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                profile.specialty,
                                style: Styles.text12Gray(context),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                color: Colors.amber, size: 18),
                            const SizedBox(width: 2),
                            Text(
                              '${profile.rating}',
                              style: Styles.text14BlackW700(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.workplace,
                      style: Styles.text12BlackW700(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.bio,
                      style: Styles.text12GrayW400(context),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showEditProfileSheet(context),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: Text(
                              l10n.tr('تعديل البيانات', 'Edit Profile'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                showDoctorPricingScheduleSheet(context),
                            icon: const Icon(Icons.tune_rounded, size: 16),
                            label: Text(
                              l10n.tr('الأسعار والمواعيد', 'Pricing & Hours'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Patient Reviews Section
              Text(
                l10n.tr(
                  'تقييمات وآراء المرضى (${state.reviews.length})',
                  'Patient Reviews (${state.reviews.length})',
                ),
                style: Styles.text14BlackW700(context),
              ),
              const SizedBox(height: 10),
              ...state.reviews.map(
                (review) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColors.indigoDark
                          : AppColors.lightGrayColor,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            review.patientName,
                            style: Styles.text12BlackW700(context),
                          ),
                          const Spacer(),
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 16),
                          const SizedBox(width: 2),
                          Text(
                            '${review.rating}',
                            style: Styles.text12BlackW700(context),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            review.dateLabel,
                            style: Styles.text11GrayW500(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        review.comment,
                        style: Styles.text12GrayW400(context),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // App Settings (Dark Mode, Language, Role Switcher, Logout)
              Text(
                l10n.tr('إعدادات التطبيق', 'App Settings'),
                style: Styles.text14BlackW700(context),
              ),
              const SizedBox(height: 10),
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, mode) {
                  final darkEnabled = mode == ThemeMode.dark;
                  return _SettingSwitchTile(
                    icon: darkEnabled
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    title: l10n.tr('الوضع الليلي', 'Dark Mode'),
                    value: darkEnabled,
                    onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                  );
                },
              ),
              const SizedBox(height: 10),
              BlocBuilder<LanguageCubit, Locale>(
                builder: (context, locale) {
                  final isEn = locale.languageCode == 'en';
                  return _SettingSwitchTile(
                    icon: Icons.language_rounded,
                    title: isEn ? 'Language: English' : 'اللغة: العربية',
                    value: isEn,
                    onChanged: (_) =>
                        context.read<LanguageCubit>().toggleLanguage(),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Quick Role Switcher (Dev/Demo)
              Text(
                l10n.tr('تبديل نوع الحساب (للتجربة)',
                    'Switch Account Role (Demo)'),
                style: Styles.text14BlackW700(context),
              ),
              const SizedBox(height: 10),
              BlocBuilder<UserSessionCubit, UserSessionState>(
                builder: (context, session) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: UserRole.values.map((role) {
                        final selected = session.role == role;
                        return ChoiceChip(
                          selected: selected,
                          avatar: Icon(
                            role.icon,
                            size: 16,
                            color: selected ? Colors.white : primary,
                          ),
                          label: Text(
                            role.localizedLabel(context),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary(context),
                            ),
                          ),
                          selectedColor: primary,
                          backgroundColor: isDark
                              ? AppColors.navyBlue
                              : AppColors.whiteColor,
                          onSelected: (_) =>
                              UserSessionCubit.switchRole(context, role),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<UserSessionCubit>().logout();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      Routes.login,
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.tr('تسجيل الخروج', 'Log Out')),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    final l10n = context.l10n;
    final current = context.read<DoctorPortalCubit>().state.profile;
    final nameCtrl = TextEditingController(text: current.name);
    final specialtyCtrl = TextEditingController(text: current.specialty);
    final workplaceCtrl = TextEditingController(text: current.workplace);
    final bioCtrl = TextEditingController(text: current.bio);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tr('تعديل بيانات الطبيب', 'Edit Doctor Profile'),
                  style: Styles.text16BlackW700(sheetCtx),
                ),
                const SizedBox(height: 14),
                LabelTextFormField(
                  controller: nameCtrl,
                  label: l10n.tr('الاسم', 'Name'),
                  hintText: 'Dr. ...',
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: specialtyCtrl,
                  label: l10n.tr('التخصص', 'Specialty'),
                  hintText: l10n.tr('استشاري روماتيزم ومناعة', 'Rheumatology Consultant'),
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: workplaceCtrl,
                  label: l10n.tr('مكان العمل / العيادة', 'Workplace / Clinic'),
                  hintText: l10n.tr('عنوان العيادة أو المستشفى', 'Clinic or hospital address'),
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: bioCtrl,
                  label: l10n.tr('نبذة مختصرة', 'Short Bio'),
                  hintText: l10n.tr('خبرتك وتخصصك...', 'Your experience...'),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<DoctorPortalCubit>().updateProfile(
                            current.copyWith(
                              name: nameCtrl.text.trim(),
                              specialty: specialtyCtrl.text.trim(),
                              workplace: workplaceCtrl.text.trim(),
                              bio: bioCtrl.text.trim(),
                            ),
                          );
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tr(
                              'تم تحديث البيانات بنجاح', 'Profile updated')),
                        ),
                      );
                    },
                    child: Text(l10n.tr('حفظ التعديلات', 'Save Changes')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingSwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(14),
        border: isDark ? Border.all(color: AppColors.indigoDark) : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: Styles.text14BlackW700(context)),
          ),
          Switch(
            value: value,
            activeThumbColor: primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
