import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';

class PharmacyModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String pharmacistNameAr;
  final String pharmacistNameEn;
  final String areaAr;
  final String areaEn;
  final String addressAr;
  final String addressEn;
  final double distanceKm;
  final double rating;
  final int reviewsCount;
  final bool isOpenNow;
  final bool is24Hours;
  final bool hasDelivery;
  final double deliveryFeeEgp;
  final String deliveryEtaAr;
  final String deliveryEtaEn;
  final String workingHoursAr;
  final String workingHoursEn;
  final String phone;
  final bool isLupusPartner;
  final int lupusDiscountPercent;
  final List<PharmacyMedicineModel> medicines;

  const PharmacyModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.pharmacistNameAr,
    required this.pharmacistNameEn,
    required this.areaAr,
    required this.areaEn,
    required this.addressAr,
    required this.addressEn,
    required this.distanceKm,
    required this.rating,
    required this.reviewsCount,
    required this.isOpenNow,
    required this.is24Hours,
    required this.hasDelivery,
    required this.deliveryFeeEgp,
    required this.deliveryEtaAr,
    required this.deliveryEtaEn,
    required this.workingHoursAr,
    required this.workingHoursEn,
    required this.phone,
    required this.isLupusPartner,
    this.lupusDiscountPercent = 0,
    required this.medicines,
  });

  String displayName(bool isArabic) => isArabic ? nameAr : nameEn;
  String displayPharmacist(bool isArabic) =>
      isArabic ? pharmacistNameAr : pharmacistNameEn;
  String displayArea(bool isArabic) => isArabic ? areaAr : areaEn;
  String displayAddress(bool isArabic) => isArabic ? addressAr : addressEn;
  String displayDeliveryEta(bool isArabic) =>
      isArabic ? deliveryEtaAr : deliveryEtaEn;
  String displayWorkingHours(bool isArabic) =>
      isArabic ? workingHoursAr : workingHoursEn;

  int get availableMedsCount =>
      medicines.where((m) => m.isAvailable).length;

  bool get hasLupusCoreMedsAvailable => medicines.any(
        (m) =>
            (m.category == PharmacyMedicineCategory.lupusCore ||
                m.category == PharmacyMedicineCategory.immunosuppressant) &&
            m.isAvailable,
      );

  List<PharmacyMedicineModel> matchingMedicines(String query) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    return medicines.where((m) => m.matchesQuery(q)).toList();
  }

  PharmacyModel copyWith({
    String? nameAr,
    String? nameEn,
    String? pharmacistNameAr,
    String? pharmacistNameEn,
    String? areaAr,
    String? areaEn,
    String? addressAr,
    String? addressEn,
    double? distanceKm,
    double? rating,
    int? reviewsCount,
    bool? isOpenNow,
    bool? is24Hours,
    bool? hasDelivery,
    double? deliveryFeeEgp,
    String? deliveryEtaAr,
    String? deliveryEtaEn,
    String? workingHoursAr,
    String? workingHoursEn,
    String? phone,
    bool? isLupusPartner,
    int? lupusDiscountPercent,
    List<PharmacyMedicineModel>? medicines,
  }) {
    return PharmacyModel(
      id: id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      pharmacistNameAr: pharmacistNameAr ?? this.pharmacistNameAr,
      pharmacistNameEn: pharmacistNameEn ?? this.pharmacistNameEn,
      areaAr: areaAr ?? this.areaAr,
      areaEn: areaEn ?? this.areaEn,
      addressAr: addressAr ?? this.addressAr,
      addressEn: addressEn ?? this.addressEn,
      distanceKm: distanceKm ?? this.distanceKm,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      is24Hours: is24Hours ?? this.is24Hours,
      hasDelivery: hasDelivery ?? this.hasDelivery,
      deliveryFeeEgp: deliveryFeeEgp ?? this.deliveryFeeEgp,
      deliveryEtaAr: deliveryEtaAr ?? this.deliveryEtaAr,
      deliveryEtaEn: deliveryEtaEn ?? this.deliveryEtaEn,
      workingHoursAr: workingHoursAr ?? this.workingHoursAr,
      workingHoursEn: workingHoursEn ?? this.workingHoursEn,
      phone: phone ?? this.phone,
      isLupusPartner: isLupusPartner ?? this.isLupusPartner,
      lupusDiscountPercent: lupusDiscountPercent ?? this.lupusDiscountPercent,
      medicines: medicines ?? this.medicines,
    );
  }
}
