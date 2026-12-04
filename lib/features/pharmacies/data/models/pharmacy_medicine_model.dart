enum MedicineAvailability {
  inStock,
  lowStock,
  outOfStock,
}

enum PharmacyMedicineCategory {
  all,
  lupusCore,
  immunosuppressant,
  supplements,
  painRelief,
  general,
}

class PharmacyMedicineModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String scientificName;
  final String strength;
  final double priceEgp;
  final MedicineAvailability availability;
  final PharmacyMedicineCategory category;
  final bool requiresPrescription;
  final String? alternativeAr;
  final String? alternativeEn;

  const PharmacyMedicineModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.scientificName,
    required this.strength,
    required this.priceEgp,
    required this.availability,
    required this.category,
    this.requiresPrescription = false,
    this.alternativeAr,
    this.alternativeEn,
  });

  String displayName(bool isArabic) => isArabic ? nameAr : nameEn;

  String? displayAlternative(bool isArabic) =>
      isArabic ? alternativeAr : alternativeEn;

  bool get isAvailable => availability != MedicineAvailability.outOfStock;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameAr.toLowerCase().contains(q) ||
        nameEn.toLowerCase().contains(q) ||
        scientificName.toLowerCase().contains(q) ||
        strength.toLowerCase().contains(q);
  }

  PharmacyMedicineModel copyWith({
    String? nameAr,
    String? nameEn,
    String? scientificName,
    String? strength,
    double? priceEgp,
    MedicineAvailability? availability,
    PharmacyMedicineCategory? category,
    bool? requiresPrescription,
    String? alternativeAr,
    String? alternativeEn,
  }) {
    return PharmacyMedicineModel(
      id: id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      scientificName: scientificName ?? this.scientificName,
      strength: strength ?? this.strength,
      priceEgp: priceEgp ?? this.priceEgp,
      availability: availability ?? this.availability,
      category: category ?? this.category,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      alternativeAr: alternativeAr ?? this.alternativeAr,
      alternativeEn: alternativeEn ?? this.alternativeEn,
    );
  }
}
