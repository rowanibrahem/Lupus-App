import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';

class ServiceItem extends StatelessWidget {
  final String? svgIcon;
  final IconData? materialIcon;
  final String title;
  final Color? accentColor;
  final VoidCallback? onTap;

  const ServiceItem({
    super.key,
    this.svgIcon,
    this.materialIcon,
    required this.title,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final iconColor = accentColor ?? AppColors.primary(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: isDark
                      ? iconColor.withValues(alpha: 0.16)
                      : AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? iconColor.withValues(alpha: 0.3)
                        : iconColor.withValues(alpha: 0.12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : iconColor)
                          .withValues(alpha: isDark ? 0.2 : 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: svgIcon != null
                    ? SvgPicture.asset(
                        svgIcon!,
                        width: 26,
                        height: 26,
                        colorFilter: ColorFilter.mode(
                          isDark ? iconColor.withValues(alpha: 0.95) : iconColor,
                          BlendMode.srcIn,
                        ),
                      )
                    : Icon(
                        materialIcon ?? Icons.apps_rounded,
                        color: iconColor,
                        size: 26,
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: Styles.text10BlackW600(context).copyWith(
                  fontSize: getResponsiveFontSize(context, fontSize: 11),
                  height: 1.25,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
