import 'package:flutter/material.dart';

enum CareProductCategory {
  all,
  sunblock,
  supplements,
  skincare,
  protectionGear,
}

class CareProductModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String brand;
  final CareProductCategory category;
  final String subtitleAr;
  final String subtitleEn;
  final String whySafeAr;
  final String whySafeEn;
  final List<String> highlightsAr;
  final List<String> highlightsEn;
  final double originalPriceEgp;
  final int partnerDiscountPercent;
  final String promoCode;
  final double rating;
  final int reviewsCount;
  final IconData icon;
  final Color accentColor;

  const CareProductModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.brand,
    required this.category,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.whySafeAr,
    required this.whySafeEn,
    required this.highlightsAr,
    required this.highlightsEn,
    required this.originalPriceEgp,
    required this.partnerDiscountPercent,
    required this.promoCode,
    required this.rating,
    required this.reviewsCount,
    required this.icon,
    required this.accentColor,
  });

  String displayName(bool isAr) => isAr ? nameAr : nameEn;
  String displaySubtitle(bool isAr) => isAr ? subtitleAr : subtitleEn;
  String displayWhySafe(bool isAr) => isAr ? whySafeAr : whySafeEn;
  List<String> displayHighlights(bool isAr) =>
      isAr ? highlightsAr : highlightsEn;

  double get discountedPriceEgp =>
      originalPriceEgp * (1 - (partnerDiscountPercent / 100));

  double get savingsEgp => originalPriceEgp - discountedPriceEgp;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameAr.toLowerCase().contains(q) ||
        nameEn.toLowerCase().contains(q) ||
        brand.toLowerCase().contains(q) ||
        subtitleAr.toLowerCase().contains(q) ||
        subtitleEn.toLowerCase().contains(q);
  }
}

class CareBundleModel {
  final String id;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final List<String> productIds;
  final double originalPriceEgp;
  final double bundlePriceEgp;
  final Color accentColor;
  final IconData icon;

  const CareBundleModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.productIds,
    required this.originalPriceEgp,
    required this.bundlePriceEgp,
    required this.accentColor,
    required this.icon,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}

class CareCartItemModel {
  final CareProductModel product;
  final int quantity;

  const CareCartItemModel({
    required this.product,
    required this.quantity,
  });

  double get lineTotal => product.discountedPriceEgp * quantity;
  double get lineSavings => product.savingsEgp * quantity;

  CareCartItemModel copyWith({int? quantity}) => CareCartItemModel(
        product: product,
        quantity: quantity ?? this.quantity,
      );
}
