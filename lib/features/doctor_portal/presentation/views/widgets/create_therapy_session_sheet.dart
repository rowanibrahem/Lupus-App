import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

Future<void> showCreateTherapySessionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _CreateTherapySessionSheet(),
  );
}

class _CreateTherapySessionSheet extends StatefulWidget {
  const _CreateTherapySessionSheet();

  @override
  State<_CreateTherapySessionSheet> createState() =>
      _CreateTherapySessionSheetState();
}

class _CreateTherapySessionSheetState
    extends State<_CreateTherapySessionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _scheduleCtrl = TextEditingController(text: 'الخميس • 8:00 م');
  final _capacityCtrl = TextEditingController(text: '25');
  bool _isFree = true;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _scheduleCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = context.l10n;
    final doctorName = context.read<DoctorPortalCubit>().state.profile.name;
    final extra = _isFree
        ? l10n.tr(
            'جلسة مجانية • حتى ${_capacityCtrl.text.trim()} مشارك',
            'Free session • up to ${_capacityCtrl.text.trim()} participants',
          )
        : l10n.tr(
            'جلسة مدفوعة • حتى ${_capacityCtrl.text.trim()} مشارك',
            'Paid session • up to ${_capacityCtrl.text.trim()} participants',
          );

    context.read<PsychologicalSupportCubit>().addGroupTherapySession(
          title: _titleCtrl.text.trim(),
          hostName: doctorName,
          description: '${_descCtrl.text.trim()} ($extra)',
          scheduleLabel: _scheduleCtrl.text.trim(),
        );

    final msg = l10n.tr(
      'تم نشر الجلسة العلاجية وظهرت الآن في قسم الدعم النفسي للمرضى',
      'Therapy session published and now visible in Psychological Support',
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
      child: Form(
        key: _formKey,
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
                l10n.tr('إنشاء جلسة علاجية جماعية',
                    'Create Group Therapy Session'),
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.tr(
                  'ستظهر الجلسة مباشرة للمرضى في قسم الدعم النفسي',
                  'This session will appear immediately for patients in Psychological Support',
                ),
                style: Styles.text12Gray(context),
              ),
              const SizedBox(height: 16),
              LabelTextFormField(
                controller: _titleCtrl,
                label: l10n.tr('عنوان الجلسة', 'Session Title'),
                hintText: l10n.tr(
                  'مثال: التعايش الإيجابي مع نوبات الذئبة',
                  'e.g. Coping positively with lupus flares',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.tr('يرجى إدخال عنوان الجلسة', 'Please enter a title')
                    : null,
              ),
              const SizedBox(height: 14),
              LabelTextFormField(
                controller: _descCtrl,
                label: l10n.tr('وصف مختصر للجلسة', 'Short Description'),
                hintText: l10n.tr(
                  'محاور الجلسة وكيف ستساعد المرضى...',
                  'Topics covered and how it helps patients...',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.tr(
                        'يرجى إدخال وصف للجلسة', 'Please enter a description')
                    : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: LabelTextFormField(
                      controller: _scheduleCtrl,
                      label: l10n.tr('الموعد', 'Schedule'),
                      hintText: l10n.tr('الخميس • 8:00 م', 'Thu • 8:00 PM'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.tr(
                              'يرجى تحديد الموعد', 'Please enter a schedule')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabelTextFormField(
                      controller: _capacityCtrl,
                      label: l10n.tr('أقصى عدد', 'Max Capacity'),
                      hintText: '25',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.volunteer_activism_outlined, color: primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.tr('جلسة مجانية لدعم المرضى',
                            'Free session to support patients'),
                        style: Styles.text14BlackW700(context),
                      ),
                    ),
                    Switch(
                      value: _isFree,
                      activeThumbColor: primary,
                      onChanged: (v) => setState(() => _isFree = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.publish_rounded),
                  label: Text(l10n.tr(
                      'نشر الجلسة للمرضى', 'Publish Session to Patients')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
