enum ReservationFulfillment {
  pickup,
  delivery,
}

enum ReservationStatus {
  pending,
  confirmed,
  preparing,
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
  final String patientName;
  final String? prescriptionFileName;
  final String? pharmacistReply;
  final String? suggestedAlternative;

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
    this.patientName = 'مريم أحمد',
    this.prescriptionFileName,
    this.pharmacistReply,
    this.suggestedAlternative,
  });

  bool get isPrescriptionOrder =>
      prescriptionFileName != null && prescriptionFileName!.isNotEmpty;

  double get totalPriceEgp =>
      (unitPriceEgp * quantity) +
      (fulfillment == ReservationFulfillment.delivery ? deliveryFeeEgp : 0);

  String displayPharmacyName(bool isArabic) =>
      isArabic ? pharmacyNameAr : pharmacyNameEn;

  String displayMedicineName(bool isArabic) =>
      isArabic ? medicineNameAr : medicineNameEn;

  PharmacyReservationModel copyWith({
    ReservationStatus? status,
    double? unitPriceEgp,
    String? pharmacistReply,
    String? suggestedAlternative,
  }) {
    return PharmacyReservationModel(
      id: id,
      pharmacyId: pharmacyId,
      pharmacyNameAr: pharmacyNameAr,
      pharmacyNameEn: pharmacyNameEn,
      medicineId: medicineId,
      medicineNameAr: medicineNameAr,
      medicineNameEn: medicineNameEn,
      strength: strength,
      quantity: quantity,
      unitPriceEgp: unitPriceEgp ?? this.unitPriceEgp,
      deliveryFeeEgp: deliveryFeeEgp,
      fulfillment: fulfillment,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress,
      notes: notes,
      createdAt: createdAt,
      patientName: patientName,
      prescriptionFileName: prescriptionFileName,
      pharmacistReply: pharmacistReply ?? this.pharmacistReply,
      suggestedAlternative: suggestedAlternative ?? this.suggestedAlternative,
    );
  }
}
