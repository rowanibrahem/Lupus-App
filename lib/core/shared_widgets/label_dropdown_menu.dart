import 'package:flutter/material.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class LabelDropdownMenu<T> extends StatelessWidget {
  final String label;
  final T? initialSelection;
  final ValueChanged<T?>? onSelected;
  final List<DropdownMenuEntry<T>> dropdownMenuEntries;
  final Widget? leadingIcon; // Added for the City icon
  final double? width;

  const LabelDropdownMenu({
    super.key,
    required this.label,
    required this.dropdownMenuEntries,
    this.initialSelection,
    this.onSelected,
    this.leadingIcon,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = AppColors.isDark(context)
        ? AppColors.indigoDark
        : Colors.grey.shade200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: AppColors.textPrimary(context),
            fontWeight: FontWeight.w600,
            fontSize: 12,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        DropdownMenu<T>(
          width: width,
          initialSelection: initialSelection,
          leadingIcon: leadingIcon,
          onSelected: onSelected,
          trailingIcon: const Icon(Icons.keyboard_arrow_down),
          selectedTrailingIcon: const Icon(Icons.keyboard_arrow_up),
          dropdownMenuEntries: dropdownMenuEntries,
          inputDecorationTheme: InputDecorationTheme(
            filled: false,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.primary(context)),
            ),
          ),
        ),
      ],
    );
  }
}
