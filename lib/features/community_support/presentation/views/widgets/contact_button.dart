import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class ContactButton extends StatelessWidget {
  const ContactButton({
    super.key,
    required this.label,
    required this.svgPicture,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final String svgPicture;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final bgColor = filled
        ? AppColors.primaryColor
        : (AppColors.isDark(context)
            ? AppColors.deepBlue
            : const Color(0xFFF5EEFF));
    final fgColor = filled ? Colors.white : AppColors.primary(context);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
            SvgPicture.asset(
              svgPicture,
              colorFilter: filled && !svgPicture.contains('whats')
                  ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
