import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/care_store/presentation/view_models/care_store_view_model.dart';

class CareProductDetailsView extends StatelessWidget {
  final String productId;

  const CareProductDetailsView({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = CareStoreViewModel.instance;
    final product = vm.getById(productId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: product?.brand ?? l10n.productDetailsTitle,
      ),
      body: product == null
          ? Center(child: Text(l10n.noServicesFound))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Product Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: [
                              product.accentColor
                                  .withValues(alpha: isDark ? 0.36 : 0.16),
                              product.accentColor
                                  .withValues(alpha: isDark ? 0.12 : 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: product.accentColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: product.accentColor
                                        .withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    product.icon,
                                    color: product.accentColor,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.displayName(isAr),
                                        style: Styles.text16BlackW700(context),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${product.brand} • ★ ${product.rating.toStringAsFixed(1)} (${l10n.reviewsCountLabel(product.reviewsCount)})',
                                        style: Styles.text12GrayW400(context),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.successBg(context),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    l10n.lupusSafeBadge,
                                    style: Styles.text10BlackW600(context)
                                        .copyWith(
                                      color: AppColors.successText(context),
                                    ),
                                  ),
                                ),
                                ...product.displayHighlights(isAr).map(
                                      (h) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface(context)
                                              .withValues(alpha: 0.8),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          h,
                                          style:
                                              Styles.text10BlackW600(context),
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Partner Promo Code Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6518C8), Color(0xFF8B5CF6)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_offer_rounded,
                              color: Color(0xFFFDE68A),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${l10n.partnerBrandLabel} • -${product.partnerDiscountPercent}%',
                                    style: Styles.text12WhiteW400(context)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${l10n.promoCodeLabel}: ${product.promoCode}',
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
                                  ClipboardData(text: product.promoCode),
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
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: primary,
                                    ),
                                  );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: primary,
                                elevation: 0,
                              ),
                              child: Text(l10n.copyCodeBtn),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Why Safe for Lupus
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.deepBlue
                              : AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.subtleBorder(context),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.whySafeForLupusTitle,
                              style: Styles.text14BlackW700(context),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.displayWhySafe(isAr),
                              style: Styles.text13GrayW400(context).copyWith(
                                color: AppColors.textPrimary(context),
                                height: 1.65,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Price & Add to Cart Bar
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.priceEgp(product.discountedPriceEgp),
                                style: Styles.text20BlackW700(context)
                                    .copyWith(color: primary),
                              ),
                              Text(
                                l10n.priceEgp(product.originalPriceEgp),
                                style: Styles.text12GrayW400(context).copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  vm.addToCart(product);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.addedToCartSnack,
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        backgroundColor: primary,
                                      ),
                                    );
                                },
                                icon: const Icon(
                                  Icons.add_shopping_cart_rounded,
                                  size: 19,
                                ),
                                label: Text(l10n.addToCartBtn),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
