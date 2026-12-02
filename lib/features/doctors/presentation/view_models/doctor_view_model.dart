import 'package:flutter/material.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_appointment_model.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_model.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_review_model.dart';
import 'package:uuid/uuid.dart';

enum DoctorSortMode {
  topRated,
  lowestFee,
  mostExperienced,
}

class DoctorViewModel extends ChangeNotifier {
  DoctorViewModel._() : _doctors = List<DoctorModel>.from(_seedDoctors);

  static final DoctorViewModel instance = DoctorViewModel._();

  final Uuid _uuid = const Uuid();
  final List<DoctorModel> _doctors;
  final List<DoctorAppointmentModel> _appointments = [];

  String _searchQuery = '';
  String? _selectedCityAr = 'طنطا'; // Default to Tanta so user sees initial Tanta doctors immediately
  DoctorSpecialty _selectedSpecialty = DoctorSpecialty.all;
  bool _onlineOnly = false;
  DoctorSortMode _sortMode = DoctorSortMode.topRated;

  String get searchQuery => _searchQuery;
  String? get selectedCityAr => _selectedCityAr;
  DoctorSpecialty get selectedSpecialty => _selectedSpecialty;
  bool get onlineOnly => _onlineOnly;
  DoctorSortMode get sortMode => _sortMode;

  List<DoctorModel> get allDoctors => List.unmodifiable(_doctors);
  List<DoctorAppointmentModel> get appointments =>
      List.unmodifiable(_appointments);

  List<({String ar, String en})> get availableCities => const [
        (ar: 'طنطا', en: 'Tanta'),
        (ar: 'القاهرة', en: 'Cairo'),
        (ar: 'الجيزة', en: 'Giza'),
        (ar: 'الإسكندرية', en: 'Alexandria'),
        (ar: 'المنصورة', en: 'Mansoura'),
      ];

  String selectedCityLabel(bool isArabic, String allLabel) {
    if (_selectedCityAr == null) return allLabel;
    final match = availableCities.where((c) => c.ar == _selectedCityAr);
    if (match.isEmpty) return _selectedCityAr!;
    return isArabic ? match.first.ar : match.first.en;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCity(String? cityAr) {
    if (_selectedCityAr == cityAr) return;
    _selectedCityAr = cityAr;
    notifyListeners();
  }

  void setSpecialty(DoctorSpecialty specialty) {
    if (_selectedSpecialty == specialty) return;
    _selectedSpecialty = specialty;
    notifyListeners();
  }

  void toggleOnlineOnly() {
    _onlineOnly = !_onlineOnly;
    notifyListeners();
  }

  void setSortMode(DoctorSortMode mode) {
    if (_sortMode == mode) return;
    _sortMode = mode;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCityAr = null;
    _selectedSpecialty = DoctorSpecialty.all;
    _onlineOnly = false;
    _sortMode = DoctorSortMode.topRated;
    notifyListeners();
  }

  DoctorModel? getById(String id) {
    for (final doc in _doctors) {
      if (doc.id == id) return doc;
    }
    return null;
  }

  List<DoctorModel> get filteredDoctors {
    final q = _searchQuery.trim().toLowerCase();
    final list = _doctors.where((doc) {
      if (_selectedCityAr != null && doc.cityAr != _selectedCityAr) {
        return false;
      }
      if (_selectedSpecialty != DoctorSpecialty.all &&
          doc.specialty != _selectedSpecialty) {
        return false;
      }
      if (_onlineOnly && !doc.supportsOnline) {
        return false;
      }
      if (q.isNotEmpty) {
        return doc.nameAr.toLowerCase().contains(q) ||
            doc.nameEn.toLowerCase().contains(q) ||
            doc.titleAr.toLowerCase().contains(q) ||
            doc.titleEn.toLowerCase().contains(q) ||
            doc.cityAr.toLowerCase().contains(q) ||
            doc.cityEn.toLowerCase().contains(q) ||
            doc.clinicAddressAr.toLowerCase().contains(q) ||
            doc.clinicAddressEn.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    switch (_sortMode) {
      case DoctorSortMode.topRated:
        list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
      case DoctorSortMode.lowestFee:
        list.sort((a, b) => a.consultationFeeEgp.compareTo(b.consultationFeeEgp));
      case DoctorSortMode.mostExperienced:
        list.sort((a, b) => b.experienceYears.compareTo(a.experienceYears));
    }
    return list;
  }

  // ── Reviews Business Logic ────────────────────────────────────────────────

  void addReview({
    required String doctorId,
    required int rating,
    required String comment,
    required String reviewerName,
    required List<String> tags,
  }) {
    final index = _doctors.indexWhere((d) => d.id == doctorId);
    if (index == -1) return;

    final doctor = _doctors[index];
    final review = DoctorReviewModel(
      id: _uuid.v4(),
      reviewerNameAr: reviewerName,
      reviewerNameEn: reviewerName,
      rating: rating.clamp(1, 5),
      commentAr: comment.trim(),
      commentEn: comment.trim(),
      tags: List<String>.from(tags),
      createdAt: DateTime.now(),
      helpfulCount: 0,
      isMarkedHelpfulByMe: false,
    );

    final updatedReviews = [review, ...doctor.reviews];
    _doctors[index] = doctor.copyWith(reviews: updatedReviews);
    notifyListeners();
  }

  void toggleReviewHelpful({
    required String doctorId,
    required String reviewId,
  }) {
    final docIndex = _doctors.indexWhere((d) => d.id == doctorId);
    if (docIndex == -1) return;

    final doctor = _doctors[docIndex];
    final updatedReviews = doctor.reviews.map((r) {
      if (r.id != reviewId) return r;
      final nextMarked = !r.isMarkedHelpfulByMe;
      return r.copyWith(
        isMarkedHelpfulByMe: nextMarked,
        helpfulCount: nextMarked ? r.helpfulCount + 1 : (r.helpfulCount - 1).clamp(0, 9999),
      );
    }).toList();

    _doctors[docIndex] = doctor.copyWith(reviews: updatedReviews);
    notifyListeners();
  }

  // ── Appointments Business Logic ───────────────────────────────────────────

  DoctorAppointmentModel bookAppointment({
    required DoctorModel doctor,
    required DoctorConsultationType type,
    required DateTime date,
    required String timeSlot,
    String? notes,
  }) {
    final appointment = DoctorAppointmentModel(
      id: _uuid.v4(),
      doctorId: doctor.id,
      doctorNameAr: doctor.nameAr,
      doctorNameEn: doctor.nameEn,
      cityAr: doctor.cityAr,
      cityEn: doctor.cityEn,
      consultationType: type,
      appointmentDate: date,
      timeSlot: timeSlot,
      feeEgp: doctor.consultationFeeEgp,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      createdAt: DateTime.now(),
    );
    _appointments.insert(0, appointment);
    notifyListeners();
    return appointment;
  }

  void cancelAppointment(String appointmentId) {
    _appointments.removeWhere((a) => a.id == appointmentId);
    notifyListeners();
  }

  // ── Seed Doctors (Tanta initial doctors + other governorates) ─────────────

  static final List<DoctorModel> _seedDoctors = [
    DoctorModel(
      id: 'doc_mostafa_sabra',
      nameAr: 'د. مصطفى صبرة',
      nameEn: 'Dr. Mostafa Sabra',
      titleAr: 'استشاري أمراض الروماتيزم والمناعة الذاتية',
      titleEn: 'Consultant of Rheumatology & Autoimmune Diseases',
      specialty: DoctorSpecialty.rheumatology,
      cityAr: 'طنطا',
      cityEn: 'Tanta',
      clinicAddressAr: 'شارع البحر الرئيسي، برج الأطباء، طنطا',
      clinicAddressEn: 'El-Bahr St., Doctors Tower, Tanta',
      workingHoursAr: 'السبت - الأربعاء: 4:00 م - 9:00 م',
      workingHoursEn: 'Sat - Wed: 4:00 PM - 9:00 PM',
      bioAr:
          'متخصص في تشخيص ومتابعة مرضى الذئبة الحمراء الجهازية والتهاب المفاصل المناعي، مع وضع خطط علاجية دقيقة لتقليل النوبات ومتابعة التحاليل الدورية.',
      bioEn:
          'Specialist in diagnosing and managing Systemic Lupus Erythematosus (SLE) and autoimmune arthritis, focusing on flare prevention and tailored medication plans.',
      experienceYears: 16,
      consultationFeeEgp: 350,
      waitingTimeAr: '20 دقيقة',
      waitingTimeEn: '20 mins',
      supportsOnline: true,
      isVerifiedLupusSpecialist: true,
      phone: '0403318820',
      availableSlots: const ['4:30 م', '5:30 م', '6:30 م', '7:30 م', '8:30 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_ms_1',
          reviewerNameAr: 'مريم ع.',
          reviewerNameEn: 'Maryam A.',
          rating: 5,
          commentAr:
              'دكتور ممتاز جدًا ومستمع جيد، شرحلي حالتي بهدوء ونظملي جرعات البلاكونيل والكورتيزون وبقيت أحسن بكتير.',
          commentEn:
              'Excellent and patient listener. Explained my lupus plan calmly and adjusted my Hydroxychloroquine and steroid doses — feeling much better.',
          tags: const ['good_listener', 'lupus_expert', 'accurate_diagnosis'],
          createdAt: DateTime(2026, 11, 18),
          helpfulCount: 14,
        ),
        DoctorReviewModel(
          id: 'rev_ms_2',
          reviewerNameAr: 'نورهان س.',
          reviewerNameEn: 'Nourhan S.',
          rating: 5,
          commentAr:
              'بتابع معاه من سنتين وممتاز في متابعة تحاليل الكلى والمناعة أول بأول.',
          commentEn:
              'Following up with him for two years — very thorough with kidney and immune lab tracking.',
          tags: const ['accurate_diagnosis', 'helpful_staff'],
          createdAt: DateTime(2026, 10, 29),
          helpfulCount: 9,
        ),
      ],
    ),
    DoctorModel(
      id: 'doc_mohamed_hassan',
      nameAr: 'د. محمد حسن',
      nameEn: 'Dr. Mohamed Hassan',
      titleAr: 'أخصائي الروماتيزم والمفاصل والمناعة الإكلينيكية',
      titleEn: 'Specialist in Rheumatology & Clinical Immunology',
      specialty: DoctorSpecialty.rheumatology,
      cityAr: 'طنطا',
      cityEn: 'Tanta',
      clinicAddressAr: 'شارع النادي، بجوار مستشفى طنطا الجامعي، طنطا',
      clinicAddressEn: 'El-Nady St., near Tanta University Hospital, Tanta',
      workingHoursAr: 'الأحد - الخميس: 3:00 م - 8:30 م',
      workingHoursEn: 'Sun - Thu: 3:00 PM - 8:30 PM',
      bioAr:
          'خبرة واسعة في متابعة حالات الذئبة الحمراء، آلام المفاصل المزمنة، وتنظيم مثبطات المناعة بأمان مع متابعة مستمرة للأعراض.',
      bioEn:
          'Extensive experience in lupus care, chronic joint inflammation, and safe immunosuppressant monitoring with ongoing symptom follow-up.',
      experienceYears: 12,
      consultationFeeEgp: 300,
      waitingTimeAr: '15 دقيقة',
      waitingTimeEn: '15 mins',
      supportsOnline: true,
      isVerifiedLupusSpecialist: true,
      phone: '0403345190',
      availableSlots: const ['3:30 م', '4:30 م', '6:00 م', '7:00 م', '8:00 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_mh_1',
          reviewerNameAr: 'سلمى م.',
          reviewerNameEn: 'Salma M.',
          rating: 5,
          commentAr:
              'دكتور محترم جدًا ودقيق في التشخيص، والعيادة منظمة ووقت الانتظار قليل.',
          commentEn:
              'Very respectful and accurate in diagnosis. Well-organized clinic with short wait times.',
          tags: const ['accurate_diagnosis', 'fair_wait', 'helpful_staff'],
          createdAt: DateTime(2026, 11, 12),
          helpfulCount: 11,
        ),
        DoctorReviewModel(
          id: 'rev_mh_2',
          reviewerNameAr: 'ياسمين ك.',
          reviewerNameEn: 'Yasmine K.',
          rating: 4,
          commentAr:
              'كشفه هادي وبيدي وقت كافي للرد على كل الأسئلة الخاصة بالأدوية.',
          commentEn:
              'Calm consultation and takes plenty of time answering all medication questions.',
          tags: const ['good_listener', 'lupus_expert'],
          createdAt: DateTime(2026, 10, 21),
          helpfulCount: 6,
        ),
      ],
    ),
    DoctorModel(
      id: 'doc_abeer_shahba',
      nameAr: 'أ.د. عبير شهبة',
      nameEn: 'Prof. Dr. Abeer Shahba',
      titleAr: 'أستاذ واستشاري الباطنة والروماتيزم والمناعة',
      titleEn: 'Professor & Consultant of Internal Medicine & Immunology',
      specialty: DoctorSpecialty.internalMedicine,
      cityAr: 'طنطا',
      cityEn: 'Tanta',
      clinicAddressAr: 'شارع سعيد، برج الصفوة الطبي، طنطا',
      clinicAddressEn: 'Saeed St., El-Safwa Medical Tower, Tanta',
      workingHoursAr: 'السبت - الثلاثاء: 5:00 م - 10:00 م',
      workingHoursEn: 'Sat - Tue: 5:00 PM - 10:00 PM',
      bioAr:
          'أستاذة متميزة في أمراض الباطنة والمناعة الذاتية والذئبة الحمراء، خبرة طويلة في متابعة الحالات المعقدة والحمل الآمن لمريضات الذئبة.',
      bioEn:
          'Distinguished professor in internal medicine, autoimmune diseases, and lupus care, with deep expertise in complex cases and safe pregnancy monitoring for lupus patients.',
      experienceYears: 22,
      consultationFeeEgp: 400,
      waitingTimeAr: '25 دقيقة',
      waitingTimeEn: '25 mins',
      supportsOnline: false,
      isVerifiedLupusSpecialist: true,
      phone: '0403329710',
      availableSlots: const ['5:30 م', '6:30 م', '7:30 م', '8:30 م', '9:30 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_as_1',
          reviewerNameAr: 'هدى ر.',
          reviewerNameEn: 'Hoda R.',
          rating: 5,
          commentAr:
              'أستاذة قديرة بكل معنى الكلمة، طمأنتني جدًا وتابعت معايا فترة الحمل مع الذئبة بفضل الله ثم خبرتها.',
          commentEn:
              'Truly an exceptional professor. She reassured me and guided me safely through pregnancy with lupus.',
          tags: const ['lupus_expert', 'accurate_diagnosis', 'good_listener'],
          createdAt: DateTime(2026, 11, 22),
          helpfulCount: 19,
        ),
        DoctorReviewModel(
          id: 'rev_as_2',
          reviewerNameAr: 'آية ن.',
          reviewerNameEn: 'Aya N.',
          rating: 5,
          commentAr:
              'شاطرة جدًا في تشخيص الذئبة من أول زيارة وبتشرح كل تحليل ببساطة.',
          commentEn:
              'Brilliant at diagnosing lupus from the first visit and explains every lab test clearly.',
          tags: const ['accurate_diagnosis', 'lupus_expert'],
          createdAt: DateTime(2026, 11, 5),
          helpfulCount: 12,
        ),
      ],
    ),
    DoctorModel(
      id: 'doc_cairo_1',
      nameAr: 'د. هالة المنصوري',
      nameEn: 'Dr. Hala El-Mansoury',
      titleAr: 'استشاري الروماتيزم والمناعة الإكلينيكية',
      titleEn: 'Consultant of Rheumatology & Clinical Immunology',
      specialty: DoctorSpecialty.rheumatology,
      cityAr: 'القاهرة',
      cityEn: 'Cairo',
      clinicAddressAr: 'شارع 9، المعادي، القاهرة',
      clinicAddressEn: 'Street 9, Maadi, Cairo',
      workingHoursAr: 'السبت - الأربعاء: 5:00 م - 9:30 م',
      workingHoursEn: 'Sat - Wed: 5:00 PM - 9:30 PM',
      bioAr:
          'استشاري متخصص في متابعة الذئبة الحمراء والأمراض المناعية مع توفير استشارات أونلاين لمراجعة التحاليل الدورية.',
      bioEn:
          'Consultant specialized in SLE and autoimmune care, offering convenient online follow-ups for periodic lab reviews.',
      experienceYears: 14,
      consultationFeeEgp: 450,
      waitingTimeAr: '20 دقيقة',
      waitingTimeEn: '20 mins',
      supportsOnline: true,
      isVerifiedLupusSpecialist: true,
      phone: '0223587741',
      availableSlots: const ['5:00 م', '6:00 م', '7:00 م', '8:00 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_c1_1',
          reviewerNameAr: 'رنا ط.',
          reviewerNameEn: 'Rana T.',
          rating: 5,
          commentAr: 'متابعة أونلاين ممتازة وبترد على استفسارات التحاليل بدقة.',
          commentEn:
              'Great online follow-up and very precise when reviewing lab results.',
          tags: const ['good_listener', 'lupus_expert'],
          createdAt: DateTime(2026, 11, 14),
          helpfulCount: 8,
        ),
      ],
    ),
    DoctorModel(
      id: 'doc_giza_1',
      nameAr: 'د. طارق عبد السلام',
      nameEn: 'Dr. Tarek Abdel-Salam',
      titleAr: 'استشاري أمراض الكلى والذئبة الكلوية',
      titleEn: 'Consultant of Nephrology & Lupus Nephritis',
      specialty: DoctorSpecialty.nephrology,
      cityAr: 'الجيزة',
      cityEn: 'Giza',
      clinicAddressAr: 'شارع جامعة الدول العربية، المهندسين، الجيزة',
      clinicAddressEn: 'Gamaet El-Dewal St., Mohandessin, Giza',
      workingHoursAr: 'الأحد - الأربعاء: 4:00 م - 8:30 م',
      workingHoursEn: 'Sun - Wed: 4:00 PM - 8:30 PM',
      bioAr:
          'متخصص في متابعة وظائف الكلى والوقاية من التهاب الكلى الذئبي وتفسير تحاليل الزلال والكرياتينين.',
      bioEn:
          'Specialized in kidney health, lupus nephritis prevention, and interpreting proteinuria and renal function panels.',
      experienceYears: 18,
      consultationFeeEgp: 420,
      waitingTimeAr: '25 دقيقة',
      waitingTimeEn: '25 mins',
      supportsOnline: true,
      isVerifiedLupusSpecialist: true,
      phone: '0233041198',
      availableSlots: const ['4:30 م', '5:30 م', '6:30 م', '7:30 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_g1_1',
          reviewerNameAr: 'دينا أ.',
          reviewerNameEn: 'Dina A.',
          rating: 5,
          commentAr: 'دكتور دقيق جدًا في متابعة تحاليل الكلى لمرضى الذئبة.',
          commentEn: 'Very thorough in tracking renal labs for lupus patients.',
          tags: const ['accurate_diagnosis', 'lupus_expert'],
          createdAt: DateTime(2026, 11, 8),
          helpfulCount: 7,
        ),
      ],
    ),
    DoctorModel(
      id: 'doc_alex_1',
      nameAr: 'د. نهى الجندي',
      nameEn: 'Dr. Noha El-Gendy',
      titleAr: 'استشاري الجلدية وحساسية الشمس الذئبية',
      titleEn: 'Consultant of Dermatology & Cutaneous Lupus',
      specialty: DoctorSpecialty.dermatology,
      cityAr: 'الإسكندرية',
      cityEn: 'Alexandria',
      clinicAddressAr: 'شارع فوزي معاذ، سموحة، الإسكندرية',
      clinicAddressEn: 'Fawzy Moaz St., Smouha, Alexandria',
      workingHoursAr: 'السبت - الثلاثاء: 3:00 م - 8:00 م',
      workingHoursEn: 'Sat - Tue: 3:00 PM - 8:00 PM',
      bioAr:
          'متخصصة في علاج الطفح الجلدي وحساسية الشمس المصاحبة للذئبة الحمراء واختيار روتين العناية الآمن.',
      bioEn:
          'Specialist in cutaneous lupus, photosensitivity rashes, and safe skincare routines for lupus patients.',
      experienceYears: 11,
      consultationFeeEgp: 350,
      waitingTimeAr: '15 دقيقة',
      waitingTimeEn: '15 mins',
      supportsOnline: true,
      isVerifiedLupusSpecialist: true,
      phone: '034291102',
      availableSlots: const ['3:30 م', '4:30 م', '5:30 م', '6:30 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_a1_1',
          reviewerNameAr: 'فرح س.',
          reviewerNameEn: 'Farah S.',
          rating: 5,
          commentAr: 'ساعدتني جدًا في علاج طفح الفراشة واختيار واقي شمس مناسب.',
          commentEn:
              'Helped me tremendously with malar rash care and choosing the right sunscreen.',
          tags: const ['good_listener', 'fair_wait'],
          createdAt: DateTime(2026, 11, 2),
          helpfulCount: 5,
        ),
      ],
    ),
    DoctorModel(
      id: 'doc_mansoura_1',
      nameAr: 'د. شريف العشري',
      nameEn: 'Dr. Sherif El-Ashry',
      titleAr: 'استشاري الروماتيزم والمناعة',
      titleEn: 'Consultant of Rheumatology & Immunology',
      specialty: DoctorSpecialty.rheumatology,
      cityAr: 'المنصورة',
      cityEn: 'Mansoura',
      clinicAddressAr: 'شارع الجمهورية، أمام جامعة المنصورة، المنصورة',
      clinicAddressEn: 'El-Gomhouria St., in front of Mansoura University',
      workingHoursAr: 'السبت - الأربعاء: 4:00 م - 9:00 م',
      workingHoursEn: 'Sat - Wed: 4:00 PM - 9:00 PM',
      bioAr:
          'خبرة في متابعة مرضى الذئبة الحمراء والتهابات المفاصل المناعية وتخفيف نوبات الإجهاد.',
      bioEn:
          'Experienced in managing lupus and autoimmune joint inflammation with practical flare-reduction guidance.',
      experienceYears: 13,
      consultationFeeEgp: 320,
      waitingTimeAr: '20 دقيقة',
      waitingTimeEn: '20 mins',
      supportsOnline: true,
      isVerifiedLupusSpecialist: true,
      phone: '0502248190',
      availableSlots: const ['4:30 م', '5:30 م', '6:30 م', '7:30 م'],
      reviews: [
        DoctorReviewModel(
          id: 'rev_mn_1',
          reviewerNameAr: 'إسراء ح.',
          reviewerNameEn: 'Esraa H.',
          rating: 4,
          commentAr: 'دكتور متعاون وشرحه واضح جدًا.',
          commentEn: 'Cooperative doctor with very clear explanations.',
          tags: const ['good_listener', 'fair_wait'],
          createdAt: DateTime(2026, 10, 27),
          helpfulCount: 4,
        ),
      ],
    ),
  ];
}
