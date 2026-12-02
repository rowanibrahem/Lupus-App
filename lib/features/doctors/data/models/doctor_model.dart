import 'package:lupus_app/features/doctors/data/models/doctor_review_model.dart';

enum DoctorSpecialty {
  all,
  rheumatology,
  internalMedicine,
  nephrology,
  dermatology,
}

class DoctorModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String titleAr;
  final String titleEn;
  final DoctorSpecialty specialty;
  final String cityAr;
  final String cityEn;
  final String clinicAddressAr;
  final String clinicAddressEn;
  final String workingHoursAr;
  final String workingHoursEn;
  final String bioAr;
  final String bioEn;
  final int experienceYears;
  final double consultationFeeEgp;
  final String waitingTimeAr;
  final String waitingTimeEn;
  final bool supportsOnline;
  final bool isVerifiedLupusSpecialist;
  final String phone;
  final List<String> availableSlots;
  final List<DoctorReviewModel> reviews;

  const DoctorModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.titleAr,
    required this.titleEn,
    required this.specialty,
    required this.cityAr,
    required this.cityEn,
    required this.clinicAddressAr,
    required this.clinicAddressEn,
    required this.workingHoursAr,
    required this.workingHoursEn,
    required this.bioAr,
    required this.bioEn,
    required this.experienceYears,
    required this.consultationFeeEgp,
    required this.waitingTimeAr,
    required this.waitingTimeEn,
    required this.supportsOnline,
    required this.isVerifiedLupusSpecialist,
    required this.phone,
    required this.availableSlots,
    required this.reviews,
  });

  String displayName(bool isArabic) => isArabic ? nameAr : nameEn;
  String displayTitle(bool isArabic) => isArabic ? titleAr : titleEn;
  String displayCity(bool isArabic) => isArabic ? cityAr : cityEn;
  String displayClinicAddress(bool isArabic) =>
      isArabic ? clinicAddressAr : clinicAddressEn;
  String displayWorkingHours(bool isArabic) =>
      isArabic ? workingHoursAr : workingHoursEn;
  String displayBio(bool isArabic) => isArabic ? bioAr : bioEn;
  String displayWaitingTime(bool isArabic) =>
      isArabic ? waitingTimeAr : waitingTimeEn;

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

  DoctorModel copyWith({
    List<DoctorReviewModel>? reviews,
  }) {
    return DoctorModel(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      titleAr: titleAr,
      titleEn: titleEn,
      specialty: specialty,
      cityAr: cityAr,
      cityEn: cityEn,
      clinicAddressAr: clinicAddressAr,
      clinicAddressEn: clinicAddressEn,
      workingHoursAr: workingHoursAr,
      workingHoursEn: workingHoursEn,
      bioAr: bioAr,
      bioEn: bioEn,
      experienceYears: experienceYears,
      consultationFeeEgp: consultationFeeEgp,
      waitingTimeAr: waitingTimeAr,
      waitingTimeEn: waitingTimeEn,
      supportsOnline: supportsOnline,
      isVerifiedLupusSpecialist: isVerifiedLupusSpecialist,
      phone: phone,
      availableSlots: availableSlots,
      reviews: reviews ?? this.reviews,
    );
  }
}
