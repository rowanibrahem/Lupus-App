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
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

class PharmacyProfileSettingsView extends StatelessWidget {
  const PharmacyProfileSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('ملف الصيدلية والإعدادات', 'Pharmacy & Settings')),
        actions: [
          IconButton(
            tooltip: l10n.tr('تعديل بيانات الصيدلية', 'Edit Pharmacy'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditPharmacySheet(context),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: PharmacyViewModel.instance,
        builder: (context, _) {
          final vm = PharmacyViewModel.instance;
          final pharmacy = vm.myPharmacy;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              // Pharmacy Info Card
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
                            Icons.local_pharmacy_rounded,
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
                                pharmacy.displayName(l10n.isArabic),
                                style: Styles.text16BlackW700(context),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                pharmacy.displayPharmacist(l10n.isArabic),
                                style: Styles.text12Gray(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: pharmacy.displayAddress(l10n.isArabic),
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      text: pharmacy.phone,
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.access_time_rounded,
                      text: pharmacy.displayWorkingHours(l10n.isArabic),
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.delivery_dining_outlined,
                      text: pharmacy.hasDelivery
                          ? l10n.tr(
                              'التوصيل متاح (${pharmacy.deliveryFeeEgp.toStringAsFixed(0)} ج.م • ${pharmacy.deliveryEtaAr})',
                              'Delivery available (${pharmacy.deliveryFeeEgp.toStringAsFixed(0)} EGP • ${pharmacy.deliveryEtaEn})',
                            )
                          : l10n.tr('بدون خدمة توصيل', 'No delivery service'),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showEditPharmacySheet(context),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(l10n.tr(
                            'تعديل بيانات الصيدلية والتوصيل',
                            'Edit Pharmacy & Delivery')),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Service Switches
              _SwitchCard(
                icon: Icons.delivery_dining_rounded,
                title: l10n.tr('تفعيل خدمة التوصيل للمنازل',
                    'Enable Home Delivery'),
                value: pharmacy.hasDelivery,
                onChanged: (v) =>
                    vm.updatePharmacyProfile(pharmacy.copyWith(hasDelivery: v)),
              ),
              const SizedBox(height: 10),
              _SwitchCard(
                icon: Icons.schedule_rounded,
                title: l10n.tr('خدمة 24 ساعة', 'Open 24 Hours'),
                value: pharmacy.is24Hours,
                onChanged: (v) => vm.updatePharmacyProfile(
                  pharmacy.copyWith(
                    is24Hours: v,
                    workingHoursAr: v ? 'مفتوح 24 ساعة يوميًا' : '9:00 ص - 11:00 م',
                    workingHoursEn: v ? 'Open 24 hours daily' : '9:00 AM - 11:00 PM',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Lupus Patient Special Discount Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      isDark ? Border.all(color: AppColors.indigoDark) : null,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.local_offer_rounded, color: primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tr(
                                  'خصم خاص لمرضى الذئبة',
                                  'Special Lupus Patient Discount',
                                ),
                                style: Styles.text14BlackW700(context),
                              ),
                              Text(
                                l10n.tr(
                                  'يظهر كشارة مميزة على كارت الصيدلية عند المريض',
                                  'Displayed as a badge on your pharmacy card',
                                ),
                                style: Styles.text11GrayW500(context),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: pharmacy.lupusDiscountPercent > 0,
                          activeThumbColor: primary,
                          onChanged: (v) => vm.updatePharmacyProfile(
                            pharmacy.copyWith(lupusDiscountPercent: v ? 10 : 0),
                          ),
                        ),
                      ],
                    ),
                    if (pharmacy.lupusDiscountPercent > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.tr('نسبة الخصم:', 'Discount Rate:'),
                            style: Styles.text12W500(context),
                          ),
                          Row(
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: pharmacy.lupusDiscountPercent > 5
                                    ? () => vm.updatePharmacyProfile(
                                          pharmacy.copyWith(
                                            lupusDiscountPercent:
                                                pharmacy.lupusDiscountPercent -
                                                    5,
                                          ),
                                        )
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                                color: primary,
                              ),
                              Text(
                                '${pharmacy.lupusDiscountPercent}%',
                                style: Styles.text14BlackW700(context)
                                    .copyWith(color: primary),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: pharmacy.lupusDiscountPercent < 50
                                    ? () => vm.updatePharmacyProfile(
                                          pharmacy.copyWith(
                                            lupusDiscountPercent:
                                                pharmacy.lupusDiscountPercent +
                                                    5,
                                          ),
                                        )
                                    : null,
                                icon: const Icon(Icons.add_circle_outline),
                                color: primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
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
                  return _SwitchCard(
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
                  return _SwitchCard(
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

  void _showEditPharmacySheet(BuildContext context) {
    final l10n = context.l10n;
    final vm = PharmacyViewModel.instance;
    final current = vm.myPharmacy;

    final nameCtrl = TextEditingController(text: current.nameAr);
    final pharmacistCtrl = TextEditingController(text: current.pharmacistNameAr);
    final addressCtrl = TextEditingController(text: current.addressAr);
    final phoneCtrl = TextEditingController(text: current.phone);
    final hoursCtrl = TextEditingController(text: current.workingHoursAr);
    final feeCtrl =
        TextEditingController(text: current.deliveryFeeEgp.toStringAsFixed(0));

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
                  l10n.tr('تعديل بيانات الصيدلية', 'Edit Pharmacy Profile'),
                  style: Styles.text16BlackW700(sheetCtx),
                ),
                const SizedBox(height: 14),
                LabelTextFormField(
                  controller: nameCtrl,
                  label: l10n.tr('اسم الصيدلية', 'Pharmacy Name'),
                  hintText: 'صيدلية الشفاء',
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: pharmacistCtrl,
                  label: l10n.tr('اسم الصيدلي المسؤول', 'Pharmacist Name'),
                  hintText: 'د. ...',
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: addressCtrl,
                  label: l10n.tr('العنوان', 'Address'),
                  hintText: 'طنطا - شارع البحر',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: LabelTextFormField(
                        controller: phoneCtrl,
                        label: l10n.tr('رقم التواصل', 'Phone'),
                        hintText: '010...',
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabelTextFormField(
                        controller: feeCtrl,
                        label: l10n.tr('رسوم التوصيل (ج.م)', 'Delivery (EGP)'),
                        hintText: '15',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LabelTextFormField(
                  controller: hoursCtrl,
                  label: l10n.tr('ساعات العمل', 'Working Hours'),
                  hintText: '9:00 ص - 11:00 م',
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      vm.updatePharmacyProfile(
                        current.copyWith(
                          nameAr: nameCtrl.text.trim(),
                          nameEn: nameCtrl.text.trim(),
                          pharmacistNameAr: pharmacistCtrl.text.trim(),
                          pharmacistNameEn: pharmacistCtrl.text.trim(),
                          addressAr: addressCtrl.text.trim(),
                          addressEn: addressCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          workingHoursAr: hoursCtrl.text.trim(),
                          workingHoursEn: hoursCtrl.text.trim(),
                          deliveryFeeEgp:
                              double.tryParse(feeCtrl.text.trim()) ??
                                  current.deliveryFeeEgp,
                        ),
                      );
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tr(
                            'تم تحديث بيانات الصيدلية وظهرت للمرضى',
                            'Pharmacy profile updated for patients',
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary(context)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Styles.text12W500(context)),
        ),
      ],
    );
  }
}

class _SwitchCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchCard({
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
