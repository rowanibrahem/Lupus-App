import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/label_text_form_field.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';
import 'package:lupus_app/features/medical_test/presentation/views/widgets/test_calendar_picker.dart';

class MedicalNewTestBody extends StatefulWidget {
  const MedicalNewTestBody({super.key});

  @override
  State<MedicalNewTestBody> createState() => _MedicalNewTestBodyState();
}

class _MedicalNewTestBodyState extends State<MedicalNewTestBody> {
  static const List<String> _recurrenceOptions = [
    'مرة واحدة',
    'أسبوعياً',
    'شهرياً',
    'كل 3 شهور',
    'سنوياً',
  ];

  static const List<String> _reminderOptions = [
    'قبل الموعد بيوم',
    'قبل الموعد بساعة',
    'قبل الموعد بـ 30 دقيقة',
    'قبل الموعد بـ 15 دقيقة',
    'في نفس الموعد',
    'بدون تنبيه',
  ];

  final _formKey = GlobalKey<FormState>();
  final _testNameController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  String _selectedRecurrence = 'شهرياً';
  String _selectedReminder = 'قبل الموعد بساعة';

  @override
  void dispose() {
    _testNameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    final scheduled = await MedicalTestViewModel.instance.addScheduledTest(
      testName: _testNameController.text,
      date: _selectedDate,
      time: _selectedTime,
      recurrence: _selectedRecurrence,
      location: _locationController.text,
      reminderBefore: _selectedReminder,
    );

    if (!mounted) return;

    final message = _selectedReminder == 'بدون تنبيه'
        ? l10n.scheduledTestAddedNoReminder
        : (scheduled
            ? l10n.scheduledTestAddedWithReminder(
                l10n.translateTestReminder(_selectedReminder),
              )
            : l10n.scheduledTestAddedPastTime);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary(context),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final fieldFill = isDark ? AppColors.deepBlue : AppColors.lightGrayColor;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelTextFormField(
                    label: l10n.yourTestName,
                    hintText: l10n.enterTestName,
                    controller: _testNameController,
                    validator: l10n.requiredValidator,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.testDate,
                    style: TextStyle(
                      color: AppColors.textPrimary(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TestCalendarPicker(
                    selectedDate: _selectedDate,
                    selectedRecurrence: _selectedRecurrence,
                    recurrenceOptions: _recurrenceOptions,
                    onDateChanged: (date) {
                      setState(() => _selectedDate = date);
                    },
                    onRecurrenceChanged: (recurrence) {
                      setState(() => _selectedRecurrence = recurrence);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Time & Optional Location Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.timeLabel,
                              style: TextStyle(
                                color: AppColors.textPrimary(context),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: _pickTime,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 50,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: fieldFill,
                                  borderRadius: BorderRadius.circular(14),
                                  border: isDark
                                      ? Border.all(color: AppColors.indigoDark)
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.formatTime(_selectedTime),
                                      style: Styles.text12BlackW700(context)
                                          .copyWith(
                                        color: AppColors.textSecondary(context),
                                      ),
                                    ),
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 18,
                                      color: primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.locationOptional,
                              style: TextStyle(
                                color: AppColors.textPrimary(context),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _locationController,
                              decoration: InputDecoration(
                                hintText: l10n.labNameHint,
                                filled: true,
                                fillColor: fieldFill,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: isDark
                                      ? const BorderSide(
                                          color: AppColors.indigoDark,
                                        )
                                      : BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: isDark
                                      ? const BorderSide(
                                          color: AppColors.indigoDark,
                                        )
                                      : BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: primary),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Reminder dropdown
                  Text(
                    l10n.appointmentReminder,
                    style: TextStyle(
                      color: AppColors.textPrimary(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: fieldFill,
                      borderRadius: BorderRadius.circular(14),
                      border: isDark
                          ? Border.all(color: AppColors.indigoDark)
                          : null,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedReminder,
                        isExpanded: true,
                        dropdownColor: AppColors.surface(context),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textPrimary(context),
                        ),
                        items: _reminderOptions
                            .map(
                              (option) => DropdownMenuItem<String>(
                                value: option,
                                child: Row(
                                  children: [
                                    Icon(
                                      option == 'بدون تنبيه'
                                          ? Icons.notifications_off_outlined
                                          : Icons.check_circle_outline_rounded,
                                      size: 18,
                                      color: primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.translateTestReminder(option),
                                      style: Styles.text12BlackW700(context)
                                          .copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedReminder = value);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),

        // Bottom Add button
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.add,
                style: Styles.text16WhiteW700(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
