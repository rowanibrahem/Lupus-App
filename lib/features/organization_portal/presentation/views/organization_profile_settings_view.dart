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
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';

class OrganizationProfileSettingsView extends StatelessWidget {
  const OrganizationProfileSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('ملف الجمعية والإعدادات', 'Association & Settings')),
        actions: [
          IconButton(
            tooltip: l10n.tr('تعديل بيانات الجمعية', 'Edit Association'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditAssociationSheet(context),
          ),
        ],
      ),
      body: BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
        builder: (context, state) {
          final community = state.myCommunity;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              // Association Info Card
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
                          child: Icon(
                            Icons.volunteer_activism_rounded,
                            color: primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                community.name,
                                style: Styles.text16BlackW700(context),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                community.location,
                                style: Styles.text12Gray(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      community.description,
                      style: Styles.text12GrayW400(context),
                    ),
                    const SizedBox(height: 12),
                    ...community.contactMethods.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(c.icon, size: 16, color: primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                c.label,
                                style: Styles.text12W500(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showEditAssociationSheet(context),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(l10n.tr(
                            'تعديل بيانات الجمعية', 'Edit Association Info')),
                      ),
                    ),
                  ],
                ),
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
                  return _OrgSwitchTile(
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
                  return _OrgSwitchTile(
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

  void _showEditAssociationSheet(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CommunitySupportCubit>();
    final current = cubit.state.myCommunity;
    final nameCtrl = TextEditingController(text: current.name);
    final descCtrl = TextEditingController(text: current.description);
    final locationCtrl = TextEditingController(text: current.location);
    final phoneCtrl = TextEditingController(text: current.primaryPhone);
    final existingWeb = current.contactMethods
        .where((c) => c.type == ContactMethodType.website)
        .map((c) => c.label)
        .firstOrNull;
    final webCtrl = TextEditingController(text: existingWeb ?? '');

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
                  l10n.tr('تعديل بيانات الجمعية', 'Edit Association Info'),
                  style: Styles.text16BlackW700(sheetCtx),
                ),
                const SizedBox(height: 14),
                LabelTextFormField(
                  controller: nameCtrl,
                  label: l10n.tr('اسم الجمعية', 'Association Name'),
                  hintText: 'جمعية ...',
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: descCtrl,
                  label: l10n.tr('الوصف', 'Description'),
                  hintText: l10n.tr('خدمات وأهداف الجمعية...', 'About...'),
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: locationCtrl,
                  label: l10n.tr('العنوان', 'Address'),
                  hintText: 'القاهرة - مدينة نصر',
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: phoneCtrl,
                  label: l10n.tr('رقم التواصل', 'Contact Phone'),
                  hintText: '010...',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: webCtrl,
                  label: l10n.tr('الموقع / الفيسبوك', 'Website / Facebook'),
                  hintText: 'www.example.org',
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      cubit.registerOrUpdateCommunity(
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        address: locationCtrl.text.trim(),
                        link: webCtrl.text.trim(),
                      );
                      cubit.updateCommunityProfile(
                        cubit.state.myCommunity.copyWith(
                          description: descCtrl.text.trim(),
                        ),
                      );
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tr(
                            'تم تحديث بيانات الجمعية وظهرت للمرضى',
                            'Association profile updated for patients',
                          )),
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

class _OrgSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _OrgSwitchTile({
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
