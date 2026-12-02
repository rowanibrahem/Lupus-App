import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_review_model.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/add_doctor_review_sheet.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/book_doctor_sheet.dart';

class DoctorDetailsBody extends StatelessWidget {
  final String doctorId;

  const DoctorDetailsBody({
    super.key,
    required this.doctorId,
  });

  String _tagLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'good_listener':
        return l10n.tagGoodListener;
      case 'accurate_diagnosis':
        return l10n.tagAccurateDiagnosis;
      case 'lupus_expert':
        return l10n.tagLupusExpert;
      case 'fair_wait':
        return l10n.tagFairWait;
      case 'helpful_staff':
        return l10n.tagHelpfulStaff;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isAr = l10n.isArabic;
    final vm = DoctorViewModel.instance;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final doctor = vm.getById(doctorId);
        if (doctor == null) {
          return Center(child: Text(l10n.noDoctorsFound));
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                10,
                horizontalPadding,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: isDark
                            ? const [Color(0xFF231D4B), Color(0xFF181C39)]
                            : const [Color(0xFFF3F0FA), Color(0xFFE9E3F8)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                AssetIcons.doctorIcon,
                                width: 32,
                                height: 32,
                                colorFilter: ColorFilter.mode(
                                  primary,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctor.displayName(isAr),
                                    style: Styles.text16BlackW700(context),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    doctor.displayTitle(isAr),
                                    style: Styles.text12GrayW400(context),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      if (doctor.isVerifiedLupusSpecialist)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: primary.withValues(
                                              alpha: 0.16,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            l10n.verifiedLupusDocBadge,
                                            style: Styles.text10BlackW600(
                                              context,
                                            ).copyWith(color: primary),
                                          ),
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningBg(context),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 13,
                                              color: AppColors.warningColor,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              '${doctor.averageRating.toStringAsFixed(1)} (${l10n.reviewsCountLabel(doctor.reviewsCount)})',
                                              style: Styles.text10BlackW600(
                                                context,
                                              ).copyWith(
                                                color: AppColors.warningText(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricTile(
                                label: l10n.consultationFeeLabel,
                                value: l10n.priceEgp(doctor.consultationFeeEgp),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MetricTile(
                                label: l10n.waitingTimeLabel,
                                value: doctor.displayWaitingTime(isAr),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MetricTile(
                                label: l10n.yourCityLabel,
                                value: doctor.displayCity(isAr),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => showBookDoctorSheet(
                                  context,
                                  doctor: doctor,
                                ),
                                icon: const Icon(
                                  Icons.calendar_month_rounded,
                                  size: 18,
                                ),
                                label: Text(l10n.bookAppointmentBtn),
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => showAddDoctorReviewSheet(
                                  context,
                                  doctor: doctor,
                                ),
                                icon: const Icon(
                                  Icons.rate_review_outlined,
                                  size: 18,
                                ),
                                label: Text(l10n.writeReviewBtn),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // About Doctor
                  Text(
                    l10n.aboutDoctorTitle,
                    style: Styles.text16BlackW700(context),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.subtleBorder(context),
                      ),
                    ),
                    child: Text(
                      doctor.displayBio(isAr),
                      style: Styles.text13GrayW400(context).copyWith(
                        color: AppColors.textPrimary(context)
                            .withValues(alpha: 0.88),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Clinic Info Card
                  Text(
                    l10n.clinicInfoTitle,
                    style: Styles.text16BlackW700(context),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.subtleBorder(context),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${doctor.displayCity(isAr)} — ${doctor.displayClinicAddress(isAr)}',
                                style: Styles.text12W500(context)
                                    .copyWith(height: 1.4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 18,
                              color: primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                doctor.displayWorkingHours(isAr),
                                style: Styles.text12W500(context)
                                    .copyWith(height: 1.4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: 18,
                              color: primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              doctor.phone,
                              style: Styles.text12BlackW700(context),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: doctor.phone),
                                );
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.phoneCopiedSnack),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                              },
                              child: Text(
                                l10n.copyPhoneBtn,
                                style: Styles.text11PrimaryW600(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Patient Reviews Header + Rating Breakdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.patientReviewsTitle,
                        style: Styles.text16BlackW700(context),
                      ),
                      TextButton.icon(
                        onPressed: () => showAddDoctorReviewSheet(
                          context,
                          doctor: doctor,
                        ),
                        icon: Icon(Icons.add_rounded, size: 16, color: primary),
                        label: Text(
                          l10n.writeReviewBtn,
                          style: Styles.text11PrimaryW600(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Rating Summary Breakdown Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lavenderCard(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.subtleBorder(context),
                      ),
                    ),
                    child: Row(
                      children: [
                        Column(
                          children: [
                            Text(
                              doctor.averageRating.toStringAsFixed(1),
                              style: Styles.text20BlackW700(context).copyWith(
                                fontSize: 32,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(5, (i) {
                                final star = i + 1;
                                return Icon(
                                  star <= doctor.averageRating.round()
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 16,
                                  color: AppColors.warningColor,
                                );
                              }),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.reviewsCountLabel(doctor.reviewsCount),
                              style: Styles.text11GrayW500(context),
                            ),
                          ],
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            children: [5, 4, 3, 2, 1].map((star) {
                              final fraction = doctor.starFraction(star);
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      child: Text(
                                        '$star',
                                        style: Styles.text10BlackW600(context),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 12,
                                      color: AppColors.warningColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: fraction,
                                          minHeight: 6,
                                          backgroundColor:
                                              AppColors.border(context)
                                                  .withValues(alpha: 0.5),
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Reviews List
                  if (doctor.reviews.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderCard(context),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        l10n.noReviewsYet,
                        style: Styles.text12GrayW400(context),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ...doctor.reviews.map(
                      (review) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ReviewCard(
                          review: review,
                          tagBuilder: (key) => _tagLabel(l10n, key),
                          onToggleHelpful: () => vm.toggleReviewHelpful(
                            doctorId: doctor.id,
                            reviewId: review.id,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;

  const _MetricTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface(context).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Styles.text10GrayW500(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Styles.text10BlackW600(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final DoctorReviewModel review;
  final String Function(String key) tagBuilder;
  final VoidCallback onToggleHelpful;

  const _ReviewCard({
    required this.review,
    required this.tagBuilder,
    required this.onToggleHelpful,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.subtleBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: primary.withValues(alpha: 0.14),
                child: Icon(Icons.person_rounded, size: 18, color: primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.displayReviewer(l10n.isArabic),
                      style: Styles.text12BlackW700(context),
                    ),
                    Text(
                      l10n.formatDate(review.createdAt),
                      style: Styles.text10GrayW500(context),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  return Icon(
                    i < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 15,
                    color: AppColors.warningColor,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.displayComment(l10n.isArabic),
            style: Styles.text13GrayW400(context).copyWith(
              color: AppColors.textPrimary(context).withValues(alpha: 0.9),
              height: 1.55,
            ),
          ),
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: review.tags.map((key) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isDark ? 0.2 : 0.09),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tagBuilder(key),
                    style: Styles.text10BlackW600(context).copyWith(
                      color: primary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InkWell(
              onTap: onToggleHelpful,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      review.isMarkedHelpfulByMe
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_outlined,
                      size: 15,
                      color: review.isMarkedHelpfulByMe
                          ? primary
                          : AppColors.textSecondary(context),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${l10n.helpfulBtn} (${review.helpfulCount})',
                      style: Styles.text11GrayW500(context).copyWith(
                        color: review.isMarkedHelpfulByMe
                            ? primary
                            : AppColors.textSecondary(context),
                        fontWeight: review.isMarkedHelpfulByMe
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
