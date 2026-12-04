import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/doctor_patient_chat_view.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';

class PatientMedicalProfileView extends StatelessWidget {
  final String patientId;

  const PatientMedicalProfileView({super.key, required this.patientId});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return BlocBuilder<DoctorPortalCubit, DoctorPortalState>(
      builder: (context, state) {
        final patient = state.patients[patientId];
        if (patient == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.tr('بروفايل المريض', 'Patient Profile'))),
            body: Center(
              child: Text(l10n.tr(
                  'لم يتم العثور على بيانات المريض', 'Patient not found')),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          appBar: AppBar(
            title: Text(l10n.tr('الملف الطبي للمريض', 'Patient Medical Profile')),
            actions: [
              IconButton(
                tooltip: l10n.tr('محادثة المريض', 'Chat Patient'),
                icon: const Icon(Icons.chat_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          DoctorPatientChatView(patientId: patient.id),
                    ),
                  );
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showPrescribeMedicationSheet(context, patient),
            backgroundColor: primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.medication_outlined),
            label: Text(l10n.tr('وصف دواء وجرعة', 'Prescribe Med')),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              // Patient Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      isDark ? Border.all(color: AppColors.indigoDark) : null,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(patient.avatar),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.name,
                            style: Styles.text16BlackW700(context),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.tr(
                              '${patient.gender} • ${patient.age} سنة',
                              '${patient.gender} • ${patient.age} yrs',
                            ),
                            style: Styles.text12Gray(context),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            patient.lupusType,
                            style: Styles.text11PrimaryW600(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Info Row
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.event_note_outlined,
                      title: l10n.tr('تاريخ التشخيص', 'Diagnosis Date'),
                      value: patient.diagnosisDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.warning_amber_rounded,
                      title: l10n.tr('الحساسية', 'Allergies'),
                      value: patient.allergies,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Medications Section (Synced with Patient's أدويتي)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.tr(
                      'الأدوية والجرعات (${patient.medications.length})',
                      'Medications & Doses (${patient.medications.length})',
                    ),
                    style: Styles.text16BlackW700(context),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        _showPrescribeMedicationSheet(context, patient),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.tr('إضافة دواء', 'Add Med')),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (patient.medications.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.subtleBorder(context)),
                  ),
                  child: Text(
                    l10n.tr(
                      'لا توجد أدوية مسجلة حالياً — يمكنك إضافة دواء وجرعة لتظهر مباشرة في "أدويتي" لدى المريض.',
                      'No medications yet — prescribe one to sync directly to the patient\'s My Medications.',
                    ),
                    style: Styles.text12Gray(context),
                  ),
                )
              else
                ...patient.medications.map(
                  (med) => Container(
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
                            Icon(Icons.medication_rounded,
                                color: primary, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${med.name} (${med.dosage})',
                                style: Styles.text14BlackW700(context),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                med.frequency.label,
                                style: Styles.text11PrimaryW600(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${formatQuantityArabic(med.quantityCount, med.quantityUnit)} • ${med.mealTiming} • ${l10n.formatTime(med.time)}',
                          style: Styles.text12Gray(context),
                        ),
                        if (med.notes != null && med.notes!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            l10n.tr('ملاحظة: ${med.notes}', 'Note: ${med.notes}'),
                            style: Styles.text11GrayW500(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),

              // Recent Symptoms
              Text(
                l10n.tr('آخر الأعراض المسجلة', 'Recent Symptoms'),
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: patient.recentSymptoms.map((s) {
                  return Chip(
                    avatar: const Icon(
                      Icons.monitor_heart_outlined,
                      size: 16,
                      color: AppColors.warningColor,
                    ),
                    label: Text(s, style: Styles.text12W500(context)),
                    backgroundColor: AppColors.surface(context),
                    side: BorderSide(color: AppColors.subtleBorder(context)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Attached Medical Reports
              Text(
                l10n.tr('التحاليل والتقارير المرفقة', 'Attached Lab Reports'),
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 8),
              ...patient.attachedReports.map(
                (report) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.subtleBorder(context)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.description_outlined, color: primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          report,
                          style: Styles.text12BlackW700(context),
                        ),
                      ),
                      const Icon(Icons.check_circle_outline,
                          size: 18, color: AppColors.successColor),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showPrescribeMedicationSheet(
    BuildContext context,
    PatientProfileSummary patient,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PrescribeMedicationSheet(patient: patient),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: primary),
              const SizedBox(width: 6),
              Text(title, style: Styles.text11GrayW500(context)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Styles.text12BlackW700(context),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PrescribeMedicationSheet extends StatefulWidget {
  final PatientProfileSummary patient;

  const _PrescribeMedicationSheet({required this.patient});

  @override
  State<_PrescribeMedicationSheet> createState() =>
      _PrescribeMedicationSheetState();
}

class _PrescribeMedicationSheetState extends State<_PrescribeMedicationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController(text: '200 mg');
  final _notesCtrl = TextEditingController();

  double _quantityCount = 1;
  String _quantityUnit = 'قرص';
  MedicationFrequency _frequency = MedicationFrequency.daily;
  String _mealTiming = 'بعد الأكل';
  TimeOfDay _time = const TimeOfDay(hour: 21, minute: 0);

  static const _units = ['قرص', 'كبسولة', 'حقنة', 'مل'];
  static const _mealTimings = [
    'قبل الفطار',
    'بعد الفطار',
    'بعد الغداء',
    'بعد العشاء',
    'بعد الأكل',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await context.read<DoctorPortalCubit>().prescribeMedication(
          patientId: widget.patient.id,
          name: _nameCtrl.text.trim(),
          dosage: _dosageCtrl.text.trim(),
          quantityCount: _quantityCount,
          quantityUnit: _quantityUnit,
          frequency: _frequency,
          mealTiming: _mealTiming,
          time: _time,
          notes: _notesCtrl.text.trim(),
        );

    if (!mounted) return;
    final msg = context.l10n.tr(
      'تمت إضافة "${_nameCtrl.text.trim()}" لبروفايل ${widget.patient.name} ومزامنته في "أدويتي"',
      'Added "${_nameCtrl.text.trim()}" to ${widget.patient.name} and synced to My Medications',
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
                l10n.tr('وصف دواء لـ ${widget.patient.name}',
                    'Prescribe Medication for ${widget.patient.name}'),
                style: Styles.text16BlackW700(context),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.tr(
                  'سيظهر الدواء والجرعة تلقائياً في قسم "أدويتي" لدى المريض بالتذكير',
                  'This medication will automatically appear in the patient\'s My Medications with reminders',
                ),
                style: Styles.text12Gray(context),
              ),
              const SizedBox(height: 16),
              LabelTextFormField(
                controller: _nameCtrl,
                label: l10n.tr('اسم الدواء', 'Medication Name'),
                hintText: l10n.tr(
                  'مثال: بلاكونيل / بريدنيزون / فيتامين د',
                  'e.g. Plaquenil / Prednisone / Vitamin D',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.tr('يرجى إدخال اسم الدواء', 'Please enter medication name')
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LabelTextFormField(
                      controller: _dosageCtrl,
                      label: l10n.tr('التركيز', 'Dosage'),
                      hintText: '200 mg',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.tr('أدخل التركيز', 'Enter dosage')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.tr('موعد الجرعة', 'Dose Time'),
                            style: Styles.text12BlackW700(context)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _time,
                            );
                            if (picked != null) {
                              setState(() => _time = picked);
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.subtleBorder(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.access_time, size: 18, color: primary),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.formatTime(_time),
                                  style: Styles.text12BlackW700(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(l10n.tr('الكمية والوحدة', 'Quantity & Unit'),
                  style: Styles.text12BlackW700(context)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ...[0.5, 1.0, 2.0].map((qty) {
                    final sel = _quantityCount == qty;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        selected: sel,
                        label: Text(qty == 0.5
                            ? l10n.tr('نصف', 'Half')
                            : '${qty.toInt()}'),
                        selectedColor: primary,
                        labelStyle: TextStyle(
                          color: sel
                              ? Colors.white
                              : AppColors.textPrimary(context),
                        ),
                        onSelected: (_) => setState(() => _quantityCount = qty),
                      ),
                    );
                  }),
                  const Spacer(),
                  DropdownButton<String>(
                    value: _quantityUnit,
                    underline: const SizedBox.shrink(),
                    items: _units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _quantityUnit = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.tr('التكرار', 'Frequency'),
                  style: Styles.text12BlackW700(context)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: MedicationFrequency.values.map((freq) {
                  final sel = _frequency == freq;
                  return ChoiceChip(
                    selected: sel,
                    label: Text(freq.label),
                    selectedColor: primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color:
                          sel ? Colors.white : AppColors.textPrimary(context),
                    ),
                    onSelected: (_) => setState(() => _frequency = freq),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(l10n.tr('التوقيت مع الطعام', 'Meal Timing'),
                  style: Styles.text12BlackW700(context)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _mealTimings.map((timing) {
                  final sel = _mealTiming == timing;
                  return ChoiceChip(
                    selected: sel,
                    label: Text(timing),
                    selectedColor: primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color:
                          sel ? Colors.white : AppColors.textPrimary(context),
                    ),
                    onSelected: (_) => setState(() => _mealTiming = timing),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              LabelTextFormField(
                controller: _notesCtrl,
                label: l10n.tr('ملاحظات الطبيب (اختياري)',
                    'Doctor Notes (Optional)'),
                hintText: l10n.tr(
                  'مثال: يتم تقليل الجرعة بعد أسبوعين...',
                  'e.g. Taper dose after 2 weeks...',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.tr(
                    'حفظ وإرسال لبروفايل المريض',
                    'Save & Send to Patient Profile',
                  )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
