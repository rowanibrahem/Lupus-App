class LabTestOfferModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String code;
  final double originalPriceEgp;
  final String resultEtaAr;
  final String resultEtaEn;

  const LabTestOfferModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.code,
    required this.originalPriceEgp,
    required this.resultEtaAr,
    required this.resultEtaEn,
  });

  String displayName(bool isAr) => isAr ? nameAr : nameEn;
  String displayEta(bool isAr) => isAr ? resultEtaAr : resultEtaEn;

  double discountedPrice(int discountPercent) {
    if (discountPercent <= 0) return originalPriceEgp;
    return originalPriceEgp * (1 - (discountPercent / 100));
  }

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameAr.toLowerCase().contains(q) ||
        nameEn.toLowerCase().contains(q) ||
        code.toLowerCase().contains(q);
  }
}

class LabReviewModel {
  final String id;
  final String reviewerNameAr;
  final String reviewerNameEn;
  final int rating;
  final String commentAr;
  final String commentEn;
  final List<String> tags;
  final DateTime createdAt;
  final int helpfulCount;
  final bool isMarkedHelpfulByMe;

  const LabReviewModel({
    required this.id,
    required this.reviewerNameAr,
    required this.reviewerNameEn,
    required this.rating,
    required this.commentAr,
    required this.commentEn,
    this.tags = const [],
    required this.createdAt,
    this.helpfulCount = 0,
    this.isMarkedHelpfulByMe = false,
  });

  String displayReviewer(bool isAr) => isAr ? reviewerNameAr : reviewerNameEn;
  String displayComment(bool isAr) => isAr ? commentAr : commentEn;

  LabReviewModel copyWith({
    int? helpfulCount,
    bool? isMarkedHelpfulByMe,
  }) {
    return LabReviewModel(
      id: id,
      reviewerNameAr: reviewerNameAr,
      reviewerNameEn: reviewerNameEn,
      rating: rating,
      commentAr: commentAr,
      commentEn: commentEn,
      tags: tags,
      createdAt: createdAt,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isMarkedHelpfulByMe: isMarkedHelpfulByMe ?? this.isMarkedHelpfulByMe,
    );
  }
}

class LabModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String cityAr;
  final String cityEn;
  final String addressAr;
  final String addressEn;
  final double distanceKm;
  final String workingHoursAr;
  final String workingHoursEn;
  final String phone;
  final bool isOpenNow;
  final bool hasHomeSample;
  final double homeSampleFeeEgp;
  final bool isPartner;
  final int discountPercent;
  final String? promoCode;
  final List<LabTestOfferModel> tests;
  final List<LabReviewModel> reviews;

  const LabModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.cityAr,
    required this.cityEn,
    required this.addressAr,
    required this.addressEn,
    required this.distanceKm,
    required this.workingHoursAr,
    required this.workingHoursEn,
    required this.phone,
    required this.isOpenNow,
    required this.hasHomeSample,
    required this.homeSampleFeeEgp,
    required this.isPartner,
    this.discountPercent = 0,
    this.promoCode,
    required this.tests,
    required this.reviews,
  });

  String displayName(bool isAr) => isAr ? nameAr : nameEn;
  String displayCity(bool isAr) => isAr ? cityAr : cityEn;
  String displayAddress(bool isAr) => isAr ? addressAr : addressEn;
  String displayWorkingHours(bool isAr) =>
      isAr ? workingHoursAr : workingHoursEn;

  double get averageRating {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  int get reviewsCount => reviews.length;

  double starFraction(int star) {
    if (reviews.isEmpty) return 0;
    final count = reviews.where((r) => r.rating == star).length;
    return count / reviews.length;
  }

  LabModel copyWith({List<LabReviewModel>? reviews}) {
    return LabModel(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      cityAr: cityAr,
      cityEn: cityEn,
      addressAr: addressAr,
      addressEn: addressEn,
      distanceKm: distanceKm,
      workingHoursAr: workingHoursAr,
      workingHoursEn: workingHoursEn,
      phone: phone,
      isOpenNow: isOpenNow,
      hasHomeSample: hasHomeSample,
      homeSampleFeeEgp: homeSampleFeeEgp,
      isPartner: isPartner,
      discountPercent: discountPercent,
      promoCode: promoCode,
      tests: tests,
      reviews: reviews ?? this.reviews,
    );
  }
}

enum LabSampleMethod {
  branch,
  homeSample,
}

class LabBookingModel {
  final String id;
  final String labId;
  final String labNameAr;
  final String labNameEn;
  final String testNameAr;
  final String testNameEn;
  final LabSampleMethod sampleMethod;
  final DateTime bookingDate;
  final String timeSlot;
  final double finalPriceEgp;
  final int appliedDiscountPercent;
  final String? promoCode;
  final String? address;

  const LabBookingModel({
    required this.id,
    required this.labId,
    required this.labNameAr,
    required this.labNameEn,
    required this.testNameAr,
    required this.testNameEn,
    required this.sampleMethod,
    required this.bookingDate,
    required this.timeSlot,
    required this.finalPriceEgp,
    required this.appliedDiscountPercent,
    this.promoCode,
    this.address,
  });

  String displayLabName(bool isAr) => isAr ? labNameAr : labNameEn;
  String displayTestName(bool isAr) => isAr ? testNameAr : testNameEn;
}
