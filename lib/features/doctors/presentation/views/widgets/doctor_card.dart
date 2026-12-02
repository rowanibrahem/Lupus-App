import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_model.dart';

class DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onOpenProfile;
  final VoidCallback onRate;

  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onOpenProfile,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isAr = l10n.isArabic;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenProfile,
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
              // Top Row: Avatar + Name + Rating
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [
                          primary.withValues(alpha: isDark ? 0.28 : 0.16),
                          const Color(0xFF0284C7)
                              .withValues(alpha: isDark ? 0.2 : 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.22),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AssetIcons.doctorIcon,
                      width: 28,
                      height: 28,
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
                                doctor.displayName(isAr),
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
                                    doctor.averageRating.toStringAsFixed(1),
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
                        const SizedBox(height: 3),
                        Text(
                          doctor.displayTitle(isAr),
                          style: Styles.text12GrayW400(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                                '${doctor.displayCity(isAr)} • ${doctor.displayClinicAddress(isAr)}',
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
                  if (doctor.isVerifiedLupusSpecialist)
                    _DocBadge(
                      icon: Icons.verified_rounded,
                      label: l10n.verifiedLupusDocBadge,
                      bg: primary.withValues(alpha: isDark ? 0.22 : 0.1),
                      fg: primary,
                    ),
                  _DocBadge(
                    icon: Icons.workspace_premium_outlined,
                    label: l10n.yearsExpLabel(doctor.experienceYears),
                    bg: AppColors.softSurface(context),
                    fg: AppColors.textSecondary(context),
                  ),
                  _DocBadge(
                    icon: Icons.payments_outlined,
                    label: l10n.priceEgp(doctor.consultationFeeEgp),
                    bg: AppColors.successBg(context),
                    fg: AppColors.successText(context),
                  ),
                  _DocBadge(
                    icon: Icons.reviews_outlined,
                    label: l10n.reviewsCountLabel(doctor.reviewsCount),
                    bg: AppColors.softSurface(context),
                    fg: AppColors.textSecondary(context),
                  ),
                  if (doctor.supportsOnline)
                    _DocBadge(
                      icon: Icons.videocam_outlined,
                      label: l10n.onlineAvailableBadge,
                      bg: AppColors.cyan.withValues(alpha: isDark ? 0.2 : 0.12),
                      fg: isDark ? AppColors.cyan : const Color(0xFF0E7490),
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
                      onPressed: onOpenProfile,
                      icon: const Icon(Icons.person_search_rounded, size: 17),
                      label: Text(
                        l10n.viewProfileAndReviewsBtn,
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
                        l10n.rateDoctorBtn,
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

class _DocBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  const _DocBadge({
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
