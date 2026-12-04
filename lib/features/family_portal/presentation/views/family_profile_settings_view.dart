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
import 'package:lupus_app/features/family_portal/presentation/manager/family_portal_cubit.dart';

class FamilyProfileSettingsView extends StatelessWidget {
  const FamilyProfileSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('حسابي وربط المريض', 'Profile & Patient Link')),
      ),
      body: BlocBuilder<FamilyPortalCubit, FamilyPortalState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              // Linked Patient Card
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
                          radius: 26,
                          backgroundColor: primary.withValues(alpha: 0.15),
                          child: Icon(Icons.family_restroom_rounded,
                              color: primary, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(state.caregiverName,
                                  style: Styles.text16BlackW700(context)),
                              const SizedBox(height: 3),
                              Text(
                                l10n.tr(
                                  'صلة القرابة: ${state.kinship} • المريض: ${state.linkedPatientName}',
                                  '${state.kinship} • Patient: ${state.linkedPatientName}',
                                ),
                                style: Styles.text12Gray(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.link_rounded, color: primary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.tr(
                                'كود الربط الحالي: ${state.linkedPatientCode}',
                                'Linked Code: ${state.linkedPatientCode}',
                              ),
                              style: Styles.text12BlackW700(context),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showLinkPatientSheet(context),
                            child: Text(l10n.tr('تغيير', 'Change')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Care Alert Toggles
              Text(
                l10n.tr('تنبيهات المتابعة', 'Care Alerts'),
                style: Styles.text14BlackW700(context),
              ),
              const SizedBox(height: 10),
              _FamilySwitchTile(
                icon: Icons.medication_outlined,
                title: l10n.tr(
                    'تنبيه عند تأخر أو نسيان جرعة', 'Alert on missed doses'),
                value: state.notifyMissedDose,
                onChanged: (v) =>
                    context.read<FamilyPortalCubit>().toggleMissedDoseAlert(v),
              ),
              const SizedBox(height: 10),
              _FamilySwitchTile(
                icon: Icons.science_outlined,
                title: l10n.tr(
                    'تنبيه قبل موعد التحاليل', 'Alert before medical tests'),
                value: state.notifyUpcomingTest,
                onChanged: (v) => context
                    .read<FamilyPortalCubit>()
                    .toggleUpcomingTestAlert(v),
              ),
              const SizedBox(height: 20),

              // App Settings
              Text(
                l10n.tr('إعدادات التطبيق', 'App Settings'),
                style: Styles.text14BlackW700(context),
              ),
              const SizedBox(height: 10),
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, mode) {
                  final darkEnabled = mode == ThemeMode.dark;
                  return _FamilySwitchTile(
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
                  return _FamilySwitchTile(
                    icon: Icons.language_rounded,
                    title: isEn ? 'Language: English' : 'اللغة: العربية',
                    value: isEn,
                    onChanged: (_) =>
                        context.read<LanguageCubit>().toggleLanguage(),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Quick Role Switcher (Demo)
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

  void _showLinkPatientSheet(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<FamilyPortalCubit>();
    final codeCtrl = TextEditingController(text: cubit.state.linkedPatientCode);
    final nameCtrl = TextEditingController(text: cubit.state.linkedPatientName);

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tr('ربط حساب المريض', 'Link Patient Account'),
                style: Styles.text16BlackW700(sheetCtx),
              ),
              const SizedBox(height: 14),
              LabelTextFormField(
                controller: codeCtrl,
                label: l10n.tr('كود ربط المريض', 'Patient Link Code'),
                hintText: 'LUPUS-2026',
              ),
              const SizedBox(height: 12),
              LabelTextFormField(
                controller: nameCtrl,
                label: l10n.tr('اسم المريض', 'Patient Name'),
                hintText: 'مريم أحمد',
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    cubit.linkPatientByCode(
                      codeCtrl.text.trim(),
                      patientName: nameCtrl.text.trim(),
                    );
                    Navigator.pop(sheetCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.tr('تم تحديث ربط حساب المريض بنجاح',
                            'Patient account linked successfully')),
                      ),
                    );
                  },
                  child: Text(l10n.tr('تأكيد الربط', 'Confirm Link')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FamilySwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FamilySwitchTile({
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
