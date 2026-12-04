import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_model.dart';

class PharmacyCard extends StatelessWidget {
  final PharmacyModel pharmacy;
  final String searchQuery;
  final VoidCallback onBrowseMeds;
  final VoidCallback onChat;

  const PharmacyCard({
    super.key,
    required this.pharmacy,
    required this.searchQuery,
    required this.onBrowseMeds,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isAr = l10n.isArabic;

    final matchedMeds = pharmacy.matchingMedicines(searchQuery);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onBrowseMeds,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? AppColors.indigoDark
                  : primary.withValues(alpha: 0.14),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : primary)
                    .withValues(alpha: isDark ? 0.25 : 0.07),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          primary.withValues(alpha: isDark ? 0.28 : 0.16),
                          AppColors.cyan.withValues(alpha: isDark ? 0.18 : 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.22),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AssetIcons.pharmacyIcon,
                      width: 26,
                      height: 26,
                      colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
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
                                pharmacy.displayName(isAr),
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
                                    pharmacy.rating.toStringAsFixed(1),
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
                              color: AppColors.textSecondary(context),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                pharmacy.displayAddress(isAr),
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

              // Status & Feature Badges
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _BadgeChip(
                    icon: Icons.near_me_rounded,
                    label: l10n.distanceKm(pharmacy.distanceKm),
                    bgColor: primary.withValues(alpha: isDark ? 0.22 : 0.1),
                    fgColor: primary,
                  ),
                  _BadgeChip(
                    icon: pharmacy.isOpenNow
                        ? Icons.check_circle_rounded
                        : Icons.schedule_rounded,
                    label: pharmacy.isOpenNow
                        ? (pharmacy.is24Hours
                            ? l10n.open24HoursBadge
                            : l10n.openNowBadge)
                        : l10n.closedBadge,
                    bgColor: pharmacy.isOpenNow
                        ? AppColors.successBg(context)
                        : AppColors.errorBg(context),
                    fgColor: pharmacy.isOpenNow
                        ? AppColors.successText(context)
                        : AppColors.errorColor,
                  ),
                  if (pharmacy.hasDelivery)
                    _BadgeChip(
                      icon: Icons.delivery_dining_rounded,
                      label: l10n.deliveryAvailableBadge,
                      bgColor: AppColors.cyan.withValues(
                        alpha: isDark ? 0.2 : 0.12,
                      ),
                      fgColor: isDark ? AppColors.cyan : const Color(0xFF0E7490),
                    ),
                  if (pharmacy.lupusDiscountPercent > 0)
                    _BadgeChip(
                      icon: Icons.local_offer_rounded,
                      label: l10n.tr(
                        'خصم ${pharmacy.lupusDiscountPercent}% لمرضى الذئبة',
                        '${pharmacy.lupusDiscountPercent}% Lupus Discount',
                      ),
                      bgColor: AppColors.warningBg(context),
                      fgColor: AppColors.warningText(context),
                    ),
                  _BadgeChip(
                    icon: Icons.medication_outlined,
                    label: l10n.medsAvailableCount(pharmacy.availableMedsCount),
                    bgColor: AppColors.softSurface(context),
                    fgColor: AppColors.textSecondary(context),
                  ),
                ],
              ),

              // Matched Medicine Highlight (when user searches a medicine name)
              if (matchedMeds.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        matchedMeds.first.availability ==
                                MedicineAvailability.outOfStock
                            ? Icons.info_outline_rounded
                            : Icons.verified_rounded,
                        size: 16,
                        color: matchedMeds.first.availability ==
                                MedicineAvailability.outOfStock
                            ? AppColors.errorColor
                            : AppColors.successText(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          matchedMeds.first.displayName(isAr),
                          style: Styles.text12BlackW700(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.priceEgp(matchedMeds.first.priceEgp),
                        style: Styles.text11PrimaryW600(context),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onBrowseMeds,
                      icon: const Icon(Icons.inventory_2_outlined, size: 17),
                      label: Text(
                        l10n.browseMedsBtn,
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onChat,
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                      label: Text(
                        l10n.chatPharmacistBtn,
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;

  const _BadgeChip({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fgColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: Styles.text10BlackW600(context).copyWith(color: fgColor),
          ),
        ],
      ),
    );
  }
}
