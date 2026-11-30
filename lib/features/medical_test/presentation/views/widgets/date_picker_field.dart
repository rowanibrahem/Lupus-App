import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class DatePickerField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController controller;
  final DateTime? selectedDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onDateSelected;
  final String? Function(String?)? validator;

  const DatePickerField({
    super.key,
    required this.label,
    this.hintText,
    required this.controller,
    required this.onDateSelected,
    this.selectedDate,
    this.firstDate,
    this.lastDate,
    this.validator,
  });

  Future<void> _pickDate(BuildContext context) async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final effectiveLast = lastDate ?? DateTime(now.year + 5);
    final effectiveFirst = firstDate ?? DateTime(1990);
    final initial =
        selectedDate ?? (now.isAfter(effectiveLast) ? effectiveLast : now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: effectiveFirst,
      lastDate: effectiveLast,
      locale: l10n.locale,
    );

    if (picked != null) {
      controller.text =
          DateFormat('dd / MM / yyyy', l10n.localeCode).format(picked);
      onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.w600,
            fontSize: 12,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: true,
          validator: validator,
          onTap: () => _pickDate(context),
          decoration: InputDecoration(
            hintText: hintText ?? l10n.datePlaceholder,
            prefixIcon: Icon(
              Icons.calendar_today_outlined,
              color: AppColors.textSecondary(context),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
