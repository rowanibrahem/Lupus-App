import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/labs/presentation/view_models/lab_view_model.dart';
import 'package:lupus_app/features/labs/presentation/views/widgets/add_lab_review_sheet.dart';
import 'package:lupus_app/features/labs/presentation/views/widgets/book_lab_test_sheet.dart';

class LabDetailsView extends StatelessWidget {
  final String labId;

  const LabDetailsView({
    super.key,
    required this.labId,
  });

  String _tagLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'fast_results':
        return l10n.tagFastResults;
      case 'gentle_draw':
        return l10n.tagGentleDraw;
      case 'honored_discount':
        return l10n.tagHonoredDiscount;
      case 'clean_lab':
        return l10n.tagCleanLab;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = LabViewModel.instance;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final lab = vm.getById(labId);

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg(context),
          appBar: CustomAppBar(
            title: lab?.displayName(isAr) ?? l10n.labDetailsTitle,
          ),
          body: lab == null
              ? Center(child: Text(l10n.noLabsFound))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 940),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero Info & Partner Discount Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: isDark
                                    ? const [
                                        Color(0xFF231D4B),
                                        Color(0xFF181C39),
                                      ]
                                    : const [
                                        Color(0xFFF3F0FA),
                                        Color(0xFFE9E3F8),
                                      ],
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
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0891B2)
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.biotech_rounded,
                                        color: Color(0xFF0891B2),
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            lab.displayName(isAr),
                                            style:
                                                Styles.text16BlackW700(context),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${lab.displayCity(isAr)} • ${lab.displayAddress(isAr)}',
                                            style:
                                                Styles.text12GrayW400(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${l10n.workingHoursLabel}: ${lab.displayWorkingHours(isAr)}',
                                  style: Styles.text12W500(context),
                                ),
                                const SizedBox(height: 10),
                                if (lab.isPartner && lab.promoCode != null) ...[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF6518C8),
                                          Color(0xFF8B5CF6),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.local_offer_rounded,
                                          color: Color(0xFFFDE68A),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l10n.partnerDiscountBadge(
                                                  lab.discountPercent,
                                                ),
                                                style: Styles.text12WhiteW400(
                                                  context,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                '${l10n.promoCodeLabel}: ${lab.promoCode}',
                                                style: const TextStyle(
                                                  color: Color(0xFFFDE68A),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            Clipboard.setData(
                                              ClipboardData(
                                                text: lab.promoCode!,
                                              ),
                                            );
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    l10n.promoCodeCopiedSnack,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  backgroundColor: primary,
                                                ),
                                              );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: primary,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                          ),
                                          child: Text(l10n.copyCodeBtn),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: lab.phone),
                                          );
                                          ScaffoldMessenger.of(context)
                                            ..hideCurrentSnackBar()
                                            ..showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.phoneCopiedSnack,
                                                ),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                        },
                                        icon: const Icon(
                                          Icons.phone_outlined,
                                          size: 17,
                                        ),
                                        label: Text(
                                          '${l10n.copyPhoneBtn} (${lab.phone})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    ElevatedButton.icon(
                                      onPressed: () => showAddLabReviewSheet(
                                        context,
                                        lab: lab,
                                      ),
                                      icon: const Icon(
                                        Icons.star_outline_rounded,
                                        size: 17,
                                      ),
                                      label: Text(l10n.rateLabBtn),
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Lupus Tests & Discounted Prices Section
                          Text(
                            l10n.labTestsAndPricesTitle,
                            style: Styles.text16BlackW700(context),
                          ),
                          const SizedBox(height: 10),
                          ...lab.tests.map((test) {
                            final discounted =
                                test.discountedPrice(lab.discountPercent);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.deepBlue
                                    : AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.subtleBorder(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          test.displayName(isAr),
                                          style: Styles.text14BlackW700(context),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${test.code} • ${test.displayEta(isAr)}',
                                          style: Styles.text11GrayW500(context),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Text(
                                              l10n.priceEgp(discounted),
                                              style: Styles.text14BlackW700(
                                                context,
                                              ).copyWith(color: primary),
                                            ),
                                            if (lab.discountPercent > 0) ...[
                                              const SizedBox(width: 8),
                                              Text(
                                                l10n.priceEgp(
                                                  test.originalPriceEgp,
                                                ),
                                                style: Styles.text11GrayW500(
                                                  context,
                                                ).copyWith(
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    onPressed: () => showBookLabTestSheet(
                                      context,
                                      lab: lab,
                                      test: test,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                    ),
                                    child: Text(l10n.bookTestBtn),
                                  ),
                                ],
                              ),
                            );
                          }),

                          const SizedBox(height: 18),

                          // Patient Ratings & Reviews
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.patientReviewsTitle,
                                style: Styles.text16BlackW700(context),
                              ),
                              TextButton.icon(
                                onPressed: () => showAddLabReviewSheet(
                                  context,
                                  lab: lab,
                                ),
                                icon: Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: primary,
                                ),
                                label: Text(
                                  l10n.writeReviewBtn,
                                  style: Styles.text11PrimaryW600(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Rating Summary Card
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: AppColors.lavenderCard(context),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      lab.averageRating.toStringAsFixed(1),
                                      style: Styles.text20BlackW700(context)
                                          .copyWith(
                                        fontSize: 30,
                                        color: primary,
                                      ),
                                    ),
                                    Text(
                                      l10n.reviewsCountLabel(lab.reviewsCount),
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    children: [5, 4, 3, 2, 1].map((s) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              '$s',
                                              style: Styles.text10BlackW600(
                                                context,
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
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: LinearProgressIndicator(
                                                  value: lab.starFraction(s),
                                                  minHeight: 6,
                                                  backgroundColor:
                                                      AppColors.border(context)
                                                          .withValues(
                                                    alpha: 0.45,
                                                  ),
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
                          const SizedBox(height: 12),

                          ...lab.reviews.map(
                            (rev) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.deepBlue
                                    : AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.subtleBorder(context),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 17,
                                        backgroundColor:
                                            primary.withValues(alpha: 0.14),
                                        child: Icon(
                                          Icons.person_rounded,
                                          size: 17,
                                          color: primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              rev.displayReviewer(isAr),
                                              style: Styles.text12BlackW700(
                                                context,
                                              ),
                                            ),
                                            Text(
                                              l10n.formatDate(rev.createdAt),
                                              style:
                                                  Styles.text10GrayW500(context),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: List.generate(
                                          5,
                                          (i) => Icon(
                                            i < rev.rating
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            size: 14,
                                            color: AppColors.warningColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    rev.displayComment(isAr),
                                    style: Styles.text13GrayW400(context)
                                        .copyWith(
                                      color: AppColors.textPrimary(context),
                                      height: 1.5,
                                    ),
                                  ),
                                  if (rev.tags.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: rev.tags
                                          .map(
                                            (k) => Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: primary.withValues(
                                                  alpha: isDark ? 0.2 : 0.09,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                _tagLabel(l10n, k),
                                                style: Styles.text10BlackW600(
                                                  context,
                                                ).copyWith(color: primary),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ],
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TextButton.icon(
                                      onPressed: () => vm.toggleReviewHelpful(
                                        labId: lab.id,
                                        reviewId: rev.id,
                                      ),
                                      icon: Icon(
                                        rev.isMarkedHelpfulByMe
                                            ? Icons.thumb_up_rounded
                                            : Icons.thumb_up_outlined,
                                        size: 15,
                                        color: rev.isMarkedHelpfulByMe
                                            ? primary
                                            : AppColors.textSecondary(context),
                                      ),
                                      label: Text(
                                        '${l10n.helpfulBtn} (${rev.helpfulCount})',
                                        style: Styles.text11GrayW500(context)
                                            .copyWith(
                                          color: rev.isMarkedHelpfulByMe
                                              ? primary
                                              : AppColors.textSecondary(context),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
