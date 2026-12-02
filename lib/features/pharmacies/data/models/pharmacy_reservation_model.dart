enum ReservationFulfillment {
  pickup,
  delivery,
}

enum ReservationStatus {
  confirmed,
  ready,
}

class PharmacyReservationModel {
  final String id;
  final String pharmacyId;
  final String pharmacyNameAr;
  final String pharmacyNameEn;
  final String medicineId;
  final String medicineNameAr;
  final String medicineNameEn;
  final String strength;
  final int quantity;
  final double unitPriceEgp;
  final double deliveryFeeEgp;
  final ReservationFulfillment fulfillment;
  final ReservationStatus status;
  final String? deliveryAddress;
  final String? notes;
  final DateTime createdAt;

  const PharmacyReservationModel({
    required this.id,
    required this.pharmacyId,
    required this.pharmacyNameAr,
    required this.pharmacyNameEn,
    required this.medicineId,
    required this.medicineNameAr,
    required this.medicineNameEn,
    required this.strength,
    required this.quantity,
    required this.unitPriceEgp,
    required this.deliveryFeeEgp,
    required this.fulfillment,
    required this.status,
    this.deliveryAddress,
    this.notes,
    required this.createdAt,
  });

  double get totalPriceEgp =>
      (unitPriceEgp * quantity) +
      (fulfillment == ReservationFulfillment.delivery ? deliveryFeeEgp : 0);

  String displayPharmacyName(bool isArabic) =>
      isArabic ? pharmacyNameAr : pharmacyNameEn;

  String displayMedicineName(bool isArabic) =>
      isArabic ? medicineNameAr : medicineNameEn;
}
