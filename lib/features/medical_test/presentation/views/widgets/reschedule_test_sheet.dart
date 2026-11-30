import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:lupus_app/features/medical_test/presentation/view_models/medical_test_view_model.dart';

Future<void> showRescheduleTestSheet(
  BuildContext context,
  MedicalTestModel test,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _RescheduleTestSheet(test: test),
  );
}

class _RescheduleTestSheet extends StatefulWidget {
  final MedicalTestModel test;

  const _RescheduleTestSheet({required this.test});

  @override
  State<_RescheduleTestSheet> createState() => _RescheduleTestSheetState();
}

class _RescheduleTestSheetState extends State<_RescheduleTestSheet> {
  static const List<String> _reminderOptions = [
    'قبل الموعد بيوم',
    'قبل الموعد بساعة',
    'قبل الموعد بـ 30 دقيقة',
    'قبل الموعد بـ 15 دقيقة',
    'في نفس الموعد',
    'بدون تنبيه',
  ];

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late String _selectedReminder;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _selectedDate =
        widget.test.date.isAfter(now) ? widget.test.date : tomorrow;
    _selectedTime = widget.test.time ?? const TimeOfDay(hour: 9, minute: 0);
    _selectedReminder =
        _reminderOptions.contains(widget.test.reminderBefore)
            ? widget.test.reminderBefore!
            : 'قبل الموعد بساعة';
  }

  void _applyQuickDelay(Duration delay) {
    final target = DateTime.now().add(delay);
    setState(() {
      _selectedDate = DateTime(target.year, target.month, target.day);
      _selectedTime = TimeOfDay(hour: target.hour, minute: target.minute);
    });
  }

  Future<void> _pickDate() async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      locale: l10n.locale,
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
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

  Future<void> _save() async {
    final l10n = context.l10n;
    final scheduled = await MedicalTestViewModel.instance.rescheduleTest(
      testId: widget.test.id,
      newDate: _selectedDate,
      newTime: _selectedTime,
      newReminderBefore: _selectedReminder,
    );

    if (!mounted) return;
    final primary = AppColors.primary(context);
    Navigator.pop(context);

    final formattedDate = l10n.formatDate(_selectedDate);
    final formattedTime = l10n.formatTime(_selectedTime);
    final message = l10n.rescheduledSuccess(
      formattedDate,
      formattedTime,
      _selectedReminder != 'بدون تنبيه' && scheduled,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final formattedDate =
        DateFormat('dd / MM / yyyy', l10n.localeCode).format(_selectedDate);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.rescheduleTestTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 4),
            Text(
              widget.test.testName,
              style: Styles.text12Gray(context),
            ),
            const SizedBox(height: 14),

            // Quick reschedule chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickDelayChip(
                  label: l10n.inOneHour,
                  onTap: () => _applyQuickDelay(const Duration(hours: 1)),
                ),
                _QuickDelayChip(
                  label: l10n.tomorrow,
                  onTap: () => _applyQuickDelay(const Duration(days: 1)),
                ),
                _QuickDelayChip(
                  label: l10n.inThreeDays,
                  onTap: () => _applyQuickDelay(const Duration(days: 3)),
                ),
                _QuickDelayChip(
                  label: l10n.inOneWeek,
                  onTap: () => _applyQuickDelay(const Duration(days: 7)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Date & Time pickers
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    label: l10n.newDate,
                    value: formattedDate,
                    icon: Icons.calendar_today_outlined,
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerTile(
                    label: l10n.newTime,
                    value: l10n.formatTime(_selectedTime),
                    icon: Icons.access_time_rounded,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Reminder selector
            Text(
              l10n.newAppointmentReminder,
              style: TextStyle(
                color: AppColors.textPrimary(context),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(14),
                border: AppColors.isDark(context)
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
                    color: primary,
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
                                    : Icons.notifications_active_outlined,
                                size: 18,
                                color: primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.translateTestReminder(option),
                                style: Styles.text12BlackW700(context).copyWith(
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
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(
                  Icons.update_rounded,
                  color: AppColors.whiteColor,
                  size: 20,
                ),
                label: Text(
                  l10n.saveNewAppointmentAndRemind,
                  style: Styles.text13WhiteW600(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickDelayChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickDelayChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.softSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: Styles.text11PrimaryW600(context),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.softSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: AppColors.isDark(context)
                  ? Border.all(color: AppColors.indigoDark)
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: Styles.text12BlackW700(context),
                ),
                Icon(icon, size: 18, color: primary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
