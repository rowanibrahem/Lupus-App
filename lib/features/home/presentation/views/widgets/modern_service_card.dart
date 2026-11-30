import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/home/data/models/home_service_model.dart';

class ModernServiceCard extends StatelessWidget {
  final HomeServiceModel service;

  const ModernServiceCard({
    super.key,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final l10n = context.l10n;
    final accent = service.accentColor;
    final cardBg = isDark ? AppColors.deepBlue : AppColors.whiteColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => service.open(context),
        borderRadius: BorderRadius.circular(22),
        splashColor: accent.withValues(alpha: 0.14),
        highlightColor: accent.withValues(alpha: 0.06),
        child: Ink(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accent.withValues(alpha: isDark ? 0.28 : 0.16),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : accent)
                    .withValues(alpha: isDark ? 0.28 : 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Stack(
              children: [
                // Subtle decorative corner glow
                PositionedDirectional(
                  top: -26,
                  end: -22,
                  child: Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: [
                                  accent.withValues(alpha: isDark ? 0.28 : 0.16),
                                  accent.withValues(alpha: isDark ? 0.14 : 0.08),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: accent.withValues(
                                  alpha: isDark ? 0.35 : 0.18,
                                ),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: service.svgIcon != null
                                ? SvgPicture.asset(
                                    service.svgIcon!,
                                    width: 24,
                                    height: 24,
                                    colorFilter: ColorFilter.mode(
                                      isDark
                                          ? accent.withValues(alpha: 0.95)
                                          : accent,
                                      BlendMode.srcIn,
                                    ),
                                  )
                                : Icon(
                                    service.materialIcon ?? Icons.apps_rounded,
                                    color: isDark
                                        ? accent.withValues(alpha: 0.95)
                                        : accent,
                                    size: 24,
                                  ),
                          ),
                          if (service.isAvailable)
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: accent.withValues(
                                  alpha: isDark ? 0.18 : 0.1,
                                ),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 13,
                                color: accent,
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.textSecondary(context)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                l10n.soonBadge,
                                style: Styles.text10GrayW500(context).copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.1,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        service.title,
                        style: Styles.text14BlackW700(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service.subtitle,
                        style: Styles.text11GrayW500(context).copyWith(
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
