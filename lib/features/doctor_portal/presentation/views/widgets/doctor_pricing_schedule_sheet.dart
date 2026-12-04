import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';

Future<void> showDoctorPricingScheduleSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _DoctorPricingScheduleSheet(),
  );
}

class _DoctorPricingScheduleSheet extends StatefulWidget {
  const _DoctorPricingScheduleSheet();

  @override
  State<_DoctorPricingScheduleSheet> createState() =>
      _DoctorPricingScheduleSheetState();
}

class _DoctorPricingScheduleSheetState
    extends State<_DoctorPricingScheduleSheet> {
  static const _allDays = [
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  late final TextEditingController _clinicPriceCtrl;
  late final TextEditingController _videoPriceCtrl;
  late final TextEditingController _chatPriceCtrl;
  late final TextEditingController _hoursCtrl;
  late bool _offersFree;
  late int _weeklyFreeLimit;
  late List<String> _selectedDays;

  @override
  void initState() {
    super.initState();
    final current = context.read<DoctorPortalCubit>().state.pricingSchedule;
    _clinicPriceCtrl = TextEditingController(text: '${current.clinicPrice}');
    _videoPriceCtrl =
        TextEditingController(text: '${current.onlineVideoPrice}');
    _chatPriceCtrl = TextEditingController(text: '${current.onlineChatPrice}');
    _hoursCtrl = TextEditingController(text: current.workHours);
    _offersFree = current.offersFreeConsultation;
    _weeklyFreeLimit = current.weeklyFreeLimit;
    _selectedDays = List<String>.from(current.workDays);
  }

  @override
  void dispose() {
    _clinicPriceCtrl.dispose();
    _videoPriceCtrl.dispose();
    _chatPriceCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final current = context.read<DoctorPortalCubit>().state.pricingSchedule;
    final updated = current.copyWith(
      clinicPrice: int.tryParse(_clinicPriceCtrl.text.trim()) ?? current.clinicPrice,
      onlineVideoPrice:
          int.tryParse(_videoPriceCtrl.text.trim()) ?? current.onlineVideoPrice,
      onlineChatPrice:
          int.tryParse(_chatPriceCtrl.text.trim()) ?? current.onlineChatPrice,
      offersFreeConsultation: _offersFree,
      weeklyFreeLimit: _weeklyFreeLimit,
      workDays: _selectedDays.isEmpty ? current.workDays : _selectedDays,
      workHours: _hoursCtrl.text.trim().isEmpty
          ? current.workHours
          : _hoursCtrl.text.trim(),
    );

    context.read<DoctorPortalCubit>().updatePricingSchedule(updated);
    final msg = context.l10n.tr(
      'تم حفظ الأسعار والمواعيد بنجاح',
      'Pricing & schedule saved successfully',
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.tr('إدارة الأسعار والمواعيد', 'Manage Pricing & Schedule'),
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: LabelTextFormField(
                    controller: _clinicPriceCtrl,
                    label: l10n.tr('سعر كشف العيادة (ج.م)', 'Clinic Fee (EGP)'),
                    hintText: '450',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabelTextFormField(
                    controller: _videoPriceCtrl,
                    label: l10n.tr('أونلاين فيديو (ج.م)', 'Online Video (EGP)'),
                    hintText: '300',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LabelTextFormField(
                    controller: _chatPriceCtrl,
                    label: l10n.tr('أونلاين شات (ج.م)', 'Online Chat (EGP)'),
                    hintText: '150',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabelTextFormField(
                    controller: _hoursCtrl,
                    label: l10n.tr('ساعات العمل', 'Working Hours'),
                    hintText: '5:00 PM - 10:00 PM',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.volunteer_activism_outlined, color: primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.tr('تقديم استشارة مجانية',
                                  'Offer Free Consultation'),
                              style: Styles.text14BlackW700(context),
                            ),
                            Text(
                              l10n.tr(
                                'تمنحك شارة "طبيب داعم للمجتمع"',
                                'Earns you the "Community Supporter" badge',
                              ),
                              style: Styles.text11GrayW500(context),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _offersFree,
                        activeThumbColor: primary,
                        onChanged: (v) => setState(() => _offersFree = v),
                      ),
                    ],
                  ),
                  if (_offersFree) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.tr('الحد الأقصى أسبوعياً:', 'Weekly Limit:'),
                          style: Styles.text12W500(context),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _weeklyFreeLimit > 1
                                  ? () => setState(() => _weeklyFreeLimit--)
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                              color: primary,
                            ),
                            Text(
                              '$_weeklyFreeLimit',
                              style: Styles.text16BlackW700(context),
                            ),
                            IconButton(
                              onPressed: _weeklyFreeLimit < 15
                                  ? () => setState(() => _weeklyFreeLimit++)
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
            const SizedBox(height: 16),
            Text(
              l10n.tr('أيام العمل المتاحة', 'Available Work Days'),
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _allDays.map((day) {
                final selected = _selectedDays.contains(day);
                return FilterChip(
                  selected: selected,
                  label: Text(
                    day,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected
                          ? Colors.white
                          : AppColors.textPrimary(context),
                    ),
                  ),
                  selectedColor: primary,
                  backgroundColor: AppColors.lavenderCard(context),
                  checkmarkColor: Colors.white,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedDays.add(day);
                      } else {
                        _selectedDays.remove(day);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(l10n.tr('حفظ التعديلات', 'Save Changes')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
