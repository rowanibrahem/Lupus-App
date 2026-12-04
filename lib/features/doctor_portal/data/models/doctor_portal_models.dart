import 'package:flutter/material.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';

enum ConsultationMode { clinic, onlineVideo, onlineChat, freeConsultation }

extension ConsultationModeX on ConsultationMode {
  String get labelAr {
    switch (this) {
      case ConsultationMode.clinic:
        return 'كشف عيادة';
      case ConsultationMode.onlineVideo:
        return 'أونلاين (فيديو)';
      case ConsultationMode.onlineChat:
        return 'أونلاين (شات)';
      case ConsultationMode.freeConsultation:
        return 'استشارة مجانية';
    }
  }

  String get labelEn {
    switch (this) {
      case ConsultationMode.clinic:
        return 'Clinic Visit';
      case ConsultationMode.onlineVideo:
        return 'Online (Video)';
      case ConsultationMode.onlineChat:
        return 'Online (Chat)';
      case ConsultationMode.freeConsultation:
        return 'Free Consultation';
    }
  }

  String label(bool isArabic) => isArabic ? labelAr : labelEn;

  IconData get icon {
    switch (this) {
      case ConsultationMode.clinic:
        return Icons.local_hospital_outlined;
      case ConsultationMode.onlineVideo:
        return Icons.videocam_outlined;
      case ConsultationMode.onlineChat:
        return Icons.chat_bubble_outline_rounded;
      case ConsultationMode.freeConsultation:
        return Icons.volunteer_activism_outlined;
    }
  }
}

enum BookingStatus { pending, confirmed, completed, rejected }

extension BookingStatusX on BookingStatus {
  String get labelAr {
    switch (this) {
      case BookingStatus.pending:
        return 'قيد الانتظار';
      case BookingStatus.confirmed:
        return 'مؤكدة';
      case BookingStatus.completed:
        return 'مكتملة';
      case BookingStatus.rejected:
        return 'مرفوضة';
    }
  }

  String get labelEn {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.rejected:
        return 'Rejected';
    }
  }

  String label(bool isArabic) => isArabic ? labelAr : labelEn;
}

class PrescribedMedItem {
  final String id;
  final String name;
  final String dosage;
  final double quantityCount;
  final String quantityUnit;
  final MedicationFrequency frequency;
  final String mealTiming;
  final TimeOfDay time;
  final String? notes;
  final String prescribedBy;
  final DateTime prescribedAt;

  const PrescribedMedItem({
    required this.id,
    required this.name,
    required this.dosage,
    required this.quantityCount,
    required this.quantityUnit,
    required this.frequency,
    required this.mealTiming,
    required this.time,
    this.notes,
    required this.prescribedBy,
    required this.prescribedAt,
  });
}

class PatientProfileSummary {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String avatar;
  final String lupusType;
  final String diagnosisDate;
  final String allergies;
  final List<String> recentSymptoms;
  final List<String> attachedReports;
  final List<PrescribedMedItem> medications;

  const PatientProfileSummary({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.avatar,
    required this.lupusType,
    required this.diagnosisDate,
    required this.allergies,
    required this.recentSymptoms,
    required this.attachedReports,
    required this.medications,
  });

  PatientProfileSummary copyWith({
    List<PrescribedMedItem>? medications,
  }) {
    return PatientProfileSummary(
      id: id,
      name: name,
      age: age,
      gender: gender,
      avatar: avatar,
      lupusType: lupusType,
      diagnosisDate: diagnosisDate,
      allergies: allergies,
      recentSymptoms: recentSymptoms,
      attachedReports: attachedReports,
      medications: medications ?? this.medications,
    );
  }
}

class DoctorBookingItem {
  final String id;
  final String patientId;
  final String patientName;
  final String patientAvatar;
  final ConsultationMode mode;
  final String dateLabel;
  final String timeLabel;
  final int priceEgp;
  final String patientNote;
  final BookingStatus status;
  final bool isToday;

  const DoctorBookingItem({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientAvatar,
    required this.mode,
    required this.dateLabel,
    required this.timeLabel,
    required this.priceEgp,
    required this.patientNote,
    required this.status,
    this.isToday = false,
  });

  DoctorBookingItem copyWith({BookingStatus? status}) {
    return DoctorBookingItem(
      id: id,
      patientId: patientId,
      patientName: patientName,
      patientAvatar: patientAvatar,
      mode: mode,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      priceEgp: priceEgp,
      patientNote: patientNote,
      status: status ?? this.status,
      isToday: isToday,
    );
  }
}

class PatientInquiryItem {
  final String id;
  final String patientId;
  final String patientName;
  final String patientAvatar;
  final String lupusType;
  final String question;
  final String createdAtLabel;
  final String? doctorReply;
  final bool suggestedBooking;

  const PatientInquiryItem({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientAvatar,
    required this.lupusType,
    required this.question,
    required this.createdAtLabel,
    this.doctorReply,
    this.suggestedBooking = false,
  });

  bool get isAnswered => doctorReply != null && doctorReply!.trim().isNotEmpty;

  PatientInquiryItem copyWith({
    String? doctorReply,
    bool? suggestedBooking,
  }) {
    return PatientInquiryItem(
      id: id,
      patientId: patientId,
      patientName: patientName,
      patientAvatar: patientAvatar,
      lupusType: lupusType,
      question: question,
      createdAtLabel: createdAtLabel,
      doctorReply: doctorReply ?? this.doctorReply,
      suggestedBooking: suggestedBooking ?? this.suggestedBooking,
    );
  }
}

class DoctorChatMessage {
  final String id;
  final String text;
  final bool isFromDoctor;
  final DateTime timestamp;

  const DoctorChatMessage({
    required this.id,
    required this.text,
    required this.isFromDoctor,
    required this.timestamp,
  });
}

class DoctorPricingSchedule {
  final int clinicPrice;
  final int onlineVideoPrice;
  final int onlineChatPrice;
  final bool offersFreeConsultation;
  final int weeklyFreeLimit;
  final int weeklyFreeUsed;
  final List<String> workDays;
  final String workHours;

  const DoctorPricingSchedule({
    this.clinicPrice = 450,
    this.onlineVideoPrice = 300,
    this.onlineChatPrice = 150,
    this.offersFreeConsultation = true,
    this.weeklyFreeLimit = 3,
    this.weeklyFreeUsed = 1,
    this.workDays = const ['السبت', 'الاثنين', 'الأربعاء'],
    this.workHours = '5:00 م - 10:00 م',
  });

  int get remainingFreeThisWeek =>
      (weeklyFreeLimit - weeklyFreeUsed).clamp(0, weeklyFreeLimit);

  DoctorPricingSchedule copyWith({
    int? clinicPrice,
    int? onlineVideoPrice,
    int? onlineChatPrice,
    bool? offersFreeConsultation,
    int? weeklyFreeLimit,
    int? weeklyFreeUsed,
    List<String>? workDays,
    String? workHours,
  }) {
    return DoctorPricingSchedule(
      clinicPrice: clinicPrice ?? this.clinicPrice,
      onlineVideoPrice: onlineVideoPrice ?? this.onlineVideoPrice,
      onlineChatPrice: onlineChatPrice ?? this.onlineChatPrice,
      offersFreeConsultation:
          offersFreeConsultation ?? this.offersFreeConsultation,
      weeklyFreeLimit: weeklyFreeLimit ?? this.weeklyFreeLimit,
      weeklyFreeUsed: weeklyFreeUsed ?? this.weeklyFreeUsed,
      workDays: workDays ?? this.workDays,
      workHours: workHours ?? this.workHours,
    );
  }
}

class DoctorProfileInfo {
  final String name;
  final String specialty;
  final String degree;
  final String workplace;
  final String bio;
  final int experienceYears;
  final double rating;
  final int reviewsCount;

  const DoctorProfileInfo({
    this.name = 'د. أحمد المنصوري',
    this.specialty = 'استشاري أمراض الروماتيزم والمناعة',
    this.degree = 'دكتوراه أمراض الروماتيزم - جامعة القاهرة',
    this.workplace = 'عيادة المعادي التخصصية • مستشفى السلام الدولي',
    this.bio =
        'خبرة أكثر من 12 عاماً في تشخيص ومتابعة مرضى الذئبة الحمراء الجهازية ووضع خطط علاجية آمنة طويلة المدى.',
    this.experienceYears = 12,
    this.rating = 4.9,
    this.reviewsCount = 48,
  });

  DoctorProfileInfo copyWith({
    String? name,
    String? specialty,
    String? degree,
    String? workplace,
    String? bio,
  }) {
    return DoctorProfileInfo(
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      degree: degree ?? this.degree,
      workplace: workplace ?? this.workplace,
      bio: bio ?? this.bio,
      experienceYears: experienceYears,
      rating: rating,
      reviewsCount: reviewsCount,
    );
  }
}

class DoctorReviewItem {
  final String id;
  final String patientName;
  final double rating;
  final String comment;
  final String dateLabel;

  const DoctorReviewItem({
    required this.id,
    required this.patientName,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });
}
