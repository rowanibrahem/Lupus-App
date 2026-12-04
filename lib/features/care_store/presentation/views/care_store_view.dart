import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/care_store/data/models/care_product_model.dart';
import 'package:lupus_app/features/care_store/presentation/view_models/care_store_view_model.dart';
import 'package:lupus_app/features/care_store/presentation/views/widgets/care_cart_sheet.dart';

class CareStoreView extends StatefulWidget {
  const CareStoreView({super.key});

  @override
  State<CareStoreView> createState() => _CareStoreViewState();
}

class _CareStoreViewState extends State<CareStoreView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = CareStoreViewModel.instance.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _catLabel(AppLocalizations l10n, CareProductCategory cat) {
    switch (cat) {
      case CareProductCategory.all:
        return l10n.careCatAll;
      case CareProductCategory.sunblock:
        return l10n.careCatSunblock;
      case CareProductCategory.supplements:
        return l10n.careCatSupplements;
      case CareProductCategory.skincare:
        return l10n.careCatSkincare;
      case CareProductCategory.protectionGear:
        return l10n.careCatGear;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAr = l10n.isArabic;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = CareStoreViewModel.instance;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.careStoreTitle,
        actions: [
          ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final count = vm.cartItemCount;
              return IconButton(
                onPressed: () => showCareCartSheet(context),
                tooltip: l10n.cartTitle,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.textPrimary(context),
                      size: 24,
                    ),
                    if (count > 0)
                      PositionedDirectional(
                        end: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final products = vm.filteredProducts;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero Banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: isDark
                                    ? const [
                                        Color(0xFF78350F),
                                        Color(0xFF4C1D95),
                                      ]
                                    : const [
                                        Color(0xFFF59E0B),
                                        Color(0xFF7C3AED),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withValues(alpha: 0.22),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.careStoreHeroTitle,
                                  style: Styles.text16WhiteW700(context),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  l10n.careStoreHeroSub,
                                  style: Styles.text12WhiteW400(context)
                                      .copyWith(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Search Bar
                          TextField(
                            controller: _searchController,
                            onChanged: vm.setSearchQuery,
                            style: Styles.textStyle14(context).copyWith(
                              color: AppColors.textPrimary(context),
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.careStoreSearchHint,
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.deepBlue
                                  : AppColors.lavenderCard(context),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: primary,
                                size: 22,
                              ),
                              suffixIcon: vm.searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        vm.setSearchQuery('');
                                      },
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color:
                                            AppColors.textSecondary(context),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Category Chips
                          SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: CareProductCategory.values.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final cat = CareProductCategory.values[index];
                                final selected = vm.selectedCategory == cat;
                                return ChoiceChip(
                                  label: Text(
                                    _catLabel(l10n, cat),
                                    style: Styles.text12W500(context).copyWith(
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textPrimary(context),
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  selected: selected,
                                  showCheckmark: false,
                                  selectedColor: primary,
                                  backgroundColor: isDark
                                      ? AppColors.deepBlue
                                      : AppColors.lavenderCard(context),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  onSelected: (_) => vm.setCategory(cat),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Monthly Care Bundles Carousel
                          Text(
                            l10n.careBundlesTitle,
                            style: Styles.text16BlackW700(context),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 148,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: vm.bundles.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final b = vm.bundles[index];
                                return Container(
                                  width: 270,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.deepBlue
                                        : AppColors.whiteColor,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: b.accentColor.withValues(
                                        alpha: isDark ? 0.35 : 0.25,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.title(isAr),
                                        style: Styles.text14BlackW700(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        b.desc(isAr),
                                        style: Styles.text11GrayW500(context),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          Text(
                                            l10n.priceEgp(b.bundlePriceEgp),
                                            style: Styles.text14BlackW700(
                                              context,
                                            ).copyWith(color: b.accentColor),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            l10n.priceEgp(b.originalPriceEgp),
                                            style: Styles.text10GrayW500(
                                              context,
                                            ).copyWith(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                          const Spacer(),
                                          ElevatedButton(
                                            onPressed: () {
                                              vm.addBundleToCart(b);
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
                                                    behavior: SnackBarBehavior
                                                        .floating,
                                                    backgroundColor: primary,
                                                  ),
                                                );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: b.accentColor,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: Text(
                                              l10n.addToCartBtn,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),

                          Text(
                            l10n.careProductsTitle,
                            style: Styles.text16BlackW700(context),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      28,
                    ),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.crossAxisExtent >= 740
                            ? 3
                            : (constraints.crossAxisExtent >= 460 ? 2 : 1);
                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 204,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final prod = products[index];
                              return _ProductCard(
                                product: prod,
                                onTap: () => Navigator.of(context).pushNamed(
                                  Routes.careProductDetails,
                                  arguments: prod.id,
                                ),
                                onAddToCart: () {
                                  vm.addToCart(prod);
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
                              );
                            },
                            childCount: products.length,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final CareProductModel product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: product.accentColor.withValues(
                alpha: isDark ? 0.35 : 0.2,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: product.accentColor.withValues(
                        alpha: isDark ? 0.22 : 0.14,
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      product.icon,
                      color: product.accentColor,
                      size: 22,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successBg(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '-${product.partnerDiscountPercent}%',
                      style: Styles.text10BlackW600(context).copyWith(
                        color: AppColors.successText(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                product.displayName(isAr),
                style: Styles.text12BlackW700(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${product.brand} • ★ ${product.rating.toStringAsFixed(1)}',
                style: Styles.text10GrayW500(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.priceEgp(product.discountedPriceEgp),
                        style: Styles.text14BlackW700(context)
                            .copyWith(color: primary),
                      ),
                      Text(
                        l10n.priceEgp(product.originalPriceEgp),
                        style: Styles.text10GrayW500(context).copyWith(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton.filled(
                    onPressed: onAddToCart,
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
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
