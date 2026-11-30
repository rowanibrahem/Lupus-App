import 'package:flutter/material.dart';
import 'package:lupus_app/core/theme/color_app.dart';

class CustomCard extends StatelessWidget {
  const CustomCard(
    this.child, {
    super.key,
    this.height,
    this.width,
  });

  final Widget? child;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.indigoDark) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }
}
