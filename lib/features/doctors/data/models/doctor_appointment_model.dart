enum DoctorConsultationType {
  clinic,
  online,
}

class DoctorAppointmentModel {
  final String id;
  final String doctorId;
  final String doctorNameAr;
  final String doctorNameEn;
  final String cityAr;
  final String cityEn;
  final DoctorConsultationType consultationType;
  final DateTime appointmentDate;
  final String timeSlot;
  final double feeEgp;
  final String? notes;
  final DateTime createdAt;

  const DoctorAppointmentModel({
    required this.id,
    required this.doctorId,
    required this.doctorNameAr,
    required this.doctorNameEn,
    required this.cityAr,
    required this.cityEn,
    required this.consultationType,
    required this.appointmentDate,
    required this.timeSlot,
    required this.feeEgp,
    this.notes,
    required this.createdAt,
  });

  String displayDoctorName(bool isArabic) =>
      isArabic ? doctorNameAr : doctorNameEn;
  String displayCity(bool isArabic) => isArabic ? cityAr : cityEn;
}
