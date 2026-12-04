import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/labs/data/models/lab_models.dart';

class LabCard extends StatelessWidget {
  final LabModel lab;
  final VoidCallback onOpenDetails;
  final VoidCallback onRate;

  const LabCard({
    super.key,
    required this.lab,
    required this.onOpenDetails,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenDetails,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: lab.isPartner
                  ? primary.withValues(alpha: isDark ? 0.45 : 0.3)
                  : AppColors.subtleBorder(context),
              width: lab.isPartner ? 1.4 : 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : primary)
                    .withValues(alpha: isDark ? 0.25 : 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Partner Discount Highlight Banner
              if (lab.isPartner) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? const [Color(0xFF4C1D95), Color(0xFF6D28D9)]
                          : const [Color(0xFF6518C8), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_offer_rounded,
                        color: Color(0xFFFDE68A),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.partnerDiscountBadge(lab.discountPercent),
                          style: Styles.text10BlackW600(context).copyWith(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (lab.promoCode != null)
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: lab.promoCode!),
                            );
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.promoCodeCopiedSnack,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: primary,
                                ),
                              );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  lab.promoCode!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.copy_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],

              // Lab Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0891B2)
                          .withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.biotech_rounded,
                      color: Color(0xFF0891B2),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lab.displayName(isAr),
                                style: Styles.text14BlackW700(context),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warningBg(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: AppColors.warningColor,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    lab.averageRating.toStringAsFixed(1),
                                    style: Styles.text10BlackW600(context)
                                        .copyWith(
                                      color: AppColors.warningText(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${lab.displayCity(isAr)} • ${lab.displayAddress(isAr)}',
                                style: Styles.text11GrayW500(context),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Badges Row
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _LabBadge(
                    icon: Icons.near_me_rounded,
                    label: l10n.distanceKm(lab.distanceKm),
                    bg: primary.withValues(alpha: isDark ? 0.22 : 0.1),
                    fg: primary,
                  ),
                  _LabBadge(
                    icon: lab.isOpenNow
                        ? Icons.check_circle_rounded
                        : Icons.schedule_rounded,
                    label: lab.isOpenNow ? l10n.openNowBadge : l10n.closedBadge,
                    bg: lab.isOpenNow
                        ? AppColors.successBg(context)
                        : AppColors.errorBg(context),
                    fg: lab.isOpenNow
                        ? AppColors.successText(context)
                        : AppColors.errorColor,
                  ),
                  if (lab.hasHomeSample)
                    _LabBadge(
                      icon: Icons.home_outlined,
                      label: l10n.homeSampleBadge,
                      bg: AppColors.cyan.withValues(
                        alpha: isDark ? 0.2 : 0.12,
                      ),
                      fg: isDark ? AppColors.cyan : const Color(0xFF0E7490),
                    ),
                  _LabBadge(
                    icon: Icons.reviews_outlined,
                    label: l10n.reviewsCountLabel(lab.reviewsCount),
                    bg: AppColors.softSurface(context),
                    fg: AppColors.textSecondary(context),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      onPressed: onOpenDetails,
                      icon: const Icon(Icons.science_outlined, size: 17),
                      label: Text(
                        l10n.viewLabAndPricesBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        textStyle: Styles.text12W500(context).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: onRate,
                      icon: const Icon(Icons.star_outline_rounded, size: 17),
                      label: Text(
                        l10n.rateLabBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        textStyle: Styles.text12W500(context).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  const _LabBadge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: Styles.text10BlackW600(context).copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
