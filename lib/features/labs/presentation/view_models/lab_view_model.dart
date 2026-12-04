import 'package:flutter/material.dart';
import 'package:lupus_app/features/labs/data/models/lab_models.dart';
import 'package:uuid/uuid.dart';

enum LabQuickFilter {
  all,
  partnerDiscount,
  homeSample,
  openNow,
}

enum LabSortMode {
  highestDiscount,
  topRated,
  nearest,
}

class LabViewModel extends ChangeNotifier {
  LabViewModel._() : _labs = List<LabModel>.from(_seedLabs);

  static final LabViewModel instance = LabViewModel._();

  final Uuid _uuid = const Uuid();
  final List<LabModel> _labs;
  final List<LabBookingModel> _bookings = [];

  String _searchQuery = '';
  String? _selectedCityAr = 'طنطا';
  LabQuickFilter _quickFilter = LabQuickFilter.all;
  LabSortMode _sortMode = LabSortMode.highestDiscount;

  String get searchQuery => _searchQuery;
  String? get selectedCityAr => _selectedCityAr;
  LabQuickFilter get quickFilter => _quickFilter;
  LabSortMode get sortMode => _sortMode;
  List<LabBookingModel> get bookings => List.unmodifiable(_bookings);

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

  void setQuickFilter(LabQuickFilter filter) {
    if (_quickFilter == filter) return;
    _quickFilter = filter;
    notifyListeners();
  }

  void setSortMode(LabSortMode mode) {
    if (_sortMode == mode) return;
    _sortMode = mode;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCityAr = null;
    _quickFilter = LabQuickFilter.all;
    _sortMode = LabSortMode.highestDiscount;
    notifyListeners();
  }

  LabModel? getById(String id) {
    for (final lab in _labs) {
      if (lab.id == id) return lab;
    }
    return null;
  }

  List<LabModel> get filteredLabs {
    final q = _searchQuery.trim().toLowerCase();
    final list = _labs.where((lab) {
      if (_selectedCityAr != null && lab.cityAr != _selectedCityAr) {
        return false;
      }
      switch (_quickFilter) {
        case LabQuickFilter.all:
          break;
        case LabQuickFilter.partnerDiscount:
          if (!lab.isPartner) return false;
        case LabQuickFilter.homeSample:
          if (!lab.hasHomeSample) return false;
        case LabQuickFilter.openNow:
          if (!lab.isOpenNow) return false;
      }
      if (q.isNotEmpty) {
        final matchesLab = lab.nameAr.toLowerCase().contains(q) ||
            lab.nameEn.toLowerCase().contains(q) ||
            lab.cityAr.toLowerCase().contains(q) ||
            lab.cityEn.toLowerCase().contains(q) ||
            lab.addressAr.toLowerCase().contains(q) ||
            lab.addressEn.toLowerCase().contains(q);
        final matchesTest = lab.tests.any((t) => t.matchesQuery(q));
        return matchesLab || matchesTest;
      }
      return true;
    }).toList();

    switch (_sortMode) {
      case LabSortMode.highestDiscount:
        list.sort((a, b) {
          final cmp = b.discountPercent.compareTo(a.discountPercent);
          return cmp != 0 ? cmp : b.averageRating.compareTo(a.averageRating);
        });
      case LabSortMode.topRated:
        list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
      case LabSortMode.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  // ── Reviews Business Logic ────────────────────────────────────────────────

  void addReview({
    required String labId,
    required int rating,
    required String comment,
    required String reviewerName,
    required List<String> tags,
  }) {
    final index = _labs.indexWhere((l) => l.id == labId);
    if (index == -1) return;

    final lab = _labs[index];
    final review = LabReviewModel(
      id: _uuid.v4(),
      reviewerNameAr: reviewerName,
      reviewerNameEn: reviewerName,
      rating: rating.clamp(1, 5),
      commentAr: comment.trim(),
      commentEn: comment.trim(),
      tags: List<String>.from(tags),
      createdAt: DateTime.now(),
    );

    _labs[index] = lab.copyWith(reviews: [review, ...lab.reviews]);
    notifyListeners();
  }

  void toggleReviewHelpful({
    required String labId,
    required String reviewId,
  }) {
    final labIdx = _labs.indexWhere((l) => l.id == labId);
    if (labIdx == -1) return;
    final lab = _labs[labIdx];
    final updated = lab.reviews.map((r) {
      if (r.id != reviewId) return r;
      final next = !r.isMarkedHelpfulByMe;
      return r.copyWith(
        isMarkedHelpfulByMe: next,
        helpfulCount:
            next ? r.helpfulCount + 1 : (r.helpfulCount - 1).clamp(0, 9999),
      );
    }).toList();
    _labs[labIdx] = lab.copyWith(reviews: updated);
    notifyListeners();
  }

  // ── Bookings Business Logic ───────────────────────────────────────────────

  LabBookingModel bookTest({
    required LabModel lab,
    required LabTestOfferModel test,
    required LabSampleMethod sampleMethod,
    required DateTime date,
    required String timeSlot,
    String? address,
  }) {
    final discounted = test.discountedPrice(lab.discountPercent);
    final homeFee =
        sampleMethod == LabSampleMethod.homeSample ? lab.homeSampleFeeEgp : 0.0;
    final booking = LabBookingModel(
      id: _uuid.v4(),
      labId: lab.id,
      labNameAr: lab.nameAr,
      labNameEn: lab.nameEn,
      testNameAr: test.nameAr,
      testNameEn: test.nameEn,
      sampleMethod: sampleMethod,
      bookingDate: date,
      timeSlot: timeSlot,
      finalPriceEgp: discounted + homeFee,
      appliedDiscountPercent: lab.discountPercent,
      promoCode: lab.promoCode,
      address: address?.trim().isEmpty == true ? null : address?.trim(),
    );
    _bookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  void cancelBooking(String bookingId) {
    _bookings.removeWhere((b) => b.id == bookingId);
    notifyListeners();
  }

  // ── Seed Labs (Partner Labs with Discounts + Regular City Labs) ───────────

  static const List<LabTestOfferModel> _standardLupusTests = [
    LabTestOfferModel(
      id: 't_ana',
      nameAr: 'تحليل الأجسام المضادة للنواة (ANA)',
      nameEn: 'Antinuclear Antibody (ANA)',
      code: 'ANA',
      originalPriceEgp: 420,
      resultEtaAr: 'خلال 24 ساعة',
      resultEtaEn: 'Within 24 hrs',
    ),
    LabTestOfferModel(
      id: 't_dsdna',
      nameAr: 'تحليل Anti-dsDNA للذئبة',
      nameEn: 'Anti-dsDNA Antibody',
      code: 'Anti-dsDNA',
      originalPriceEgp: 520,
      resultEtaAr: 'خلال 48 ساعة',
      resultEtaEn: 'Within 48 hrs',
    ),
    LabTestOfferModel(
      id: 't_c3c4',
      nameAr: 'تحاليل المتممات المناعية (C3 & C4)',
      nameEn: 'Complement Levels (C3 & C4)',
      code: 'C3 / C4',
      originalPriceEgp: 480,
      resultEtaAr: 'نفس اليوم',
      resultEtaEn: 'Same day',
    ),
    LabTestOfferModel(
      id: 't_cbc',
      nameAr: 'صورة دم كاملة (CBC)',
      nameEn: 'Complete Blood Count (CBC)',
      code: 'CBC',
      originalPriceEgp: 130,
      resultEtaAr: 'خلال 3 ساعات',
      resultEtaEn: 'Within 3 hrs',
    ),
    LabTestOfferModel(
      id: 't_kidney',
      nameAr: 'وظائف الكلى وزلال البول (Creatinine + ACR)',
      nameEn: 'Kidney Panel & Urine ACR',
      code: 'Kidney / ACR',
      originalPriceEgp: 260,
      resultEtaAr: 'نفس اليوم',
      resultEtaEn: 'Same day',
    ),
    LabTestOfferModel(
      id: 't_vitd',
      nameAr: 'تحليل فيتامين د (Vitamin D)',
      nameEn: 'Vitamin D (25-OH)',
      code: 'Vit D',
      originalPriceEgp: 450,
      resultEtaAr: 'خلال 24 ساعة',
      resultEtaEn: 'Within 24 hrs',
    ),
  ];

  static final List<LabModel> _seedLabs = [
    LabModel(
      id: 'lab_1',
      nameAr: 'معامل المختبر — فرع طنطا',
      nameEn: 'Al-Mokhtabar Labs — Tanta',
      cityAr: 'طنطا',
      cityEn: 'Tanta',
      addressAr: 'شارع البحر الرئيسي، أمام مستشفى الجامعة، طنطا',
      addressEn: 'El-Bahr St., opposite University Hospital, Tanta',
      distanceKm: 0.7,
      workingHoursAr: 'يوميًا: 7:30 ص - 11:00 م',
      workingHoursEn: 'Daily: 7:30 AM - 11:00 PM',
      phone: '19014',
      isOpenNow: true,
      hasHomeSample: true,
      homeSampleFeeEgp: 50,
      isPartner: true,
      discountPercent: 25,
      promoCode: 'LUPUS25',
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_1',
          reviewerNameAr: 'مريم أ.',
          reviewerNameEn: 'Maryam A.',
          rating: 5,
          commentAr:
              'طبّقوا خصم 25% بكود التطبيق فورًا، والنتائج وصلت واتساب في نفس اليوم والسحب كان هادي جدًا.',
          commentEn:
              'Applied the 25% partner code right away! Fast same-day results and gentle blood draw.',
          tags: const ['honored_discount', 'fast_results', 'gentle_draw'],
          createdAt: DateTime(2026, 11, 20),
          helpfulCount: 15,
        ),
        LabReviewModel(
          id: 'lrev_2',
          reviewerNameAr: 'سارة م.',
          reviewerNameEn: 'Sara M.',
          rating: 5,
          commentAr: 'معمل نظيف جدًا ودقيق في تحاليل المناعة C3 و C4.',
          commentEn: 'Very clean lab and accurate with C3/C4 immunology labs.',
          tags: const ['clean_lab', 'fast_results'],
          createdAt: DateTime(2026, 11, 8),
          helpfulCount: 9,
        ),
      ],
    ),
    LabModel(
      id: 'lab_2',
      nameAr: 'معامل البرج — طنطا',
      nameEn: 'Al-Borg Labs — Tanta',
      cityAr: 'طنطا',
      cityEn: 'Tanta',
      addressAr: 'شارع سعيد، برج الأطباء، طنطا',
      addressEn: 'Saeed St., Doctors Tower, Tanta',
      distanceKm: 1.3,
      workingHoursAr: 'يوميًا: 8:00 ص - 10:30 م',
      workingHoursEn: 'Daily: 8:00 AM - 10:30 PM',
      phone: '19911',
      isOpenNow: true,
      hasHomeSample: true,
      homeSampleFeeEgp: 40,
      isPartner: true,
      discountPercent: 20,
      promoCode: 'LUPUS20',
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_3',
          reviewerNameAr: 'ندى ع.',
          reviewerNameEn: 'Nada A.',
          rating: 5,
          commentAr:
              'خدمة السحب المنزلي ممتازة أيام الإجهاد والتعب، والخصم شغال على باقة الذئبة.',
          commentEn:
              'Home sample collection is wonderful on fatigue days, and the lupus discount works great.',
          tags: const ['gentle_draw', 'honored_discount'],
          createdAt: DateTime(2026, 11, 14),
          helpfulCount: 11,
        ),
      ],
    ),
    LabModel(
      id: 'lab_3',
      nameAr: 'معمل الدلتا للتحاليل الطبية',
      nameEn: 'Delta Medical Labs — Tanta',
      cityAr: 'طنطا',
      cityEn: 'Tanta',
      addressAr: 'شارع النادي، بجوار مول طنطا، طنطا',
      addressEn: 'El-Nady St., beside Tanta Mall, Tanta',
      distanceKm: 1.9,
      workingHoursAr: 'السبت - الخميس: 8:30 ص - 9:30 م',
      workingHoursEn: 'Sat - Thu: 8:30 AM - 9:30 PM',
      phone: '0403351200',
      isOpenNow: true,
      hasHomeSample: false,
      homeSampleFeeEgp: 0,
      isPartner: false,
      discountPercent: 0,
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_4',
          reviewerNameAr: 'هدى ك.',
          reviewerNameEn: 'Hoda K.',
          rating: 4,
          commentAr: 'أسعاره مناسبة جدًا والنتائج دقيقة والتعامل محترم.',
          commentEn: 'Fair pricing, accurate results, and respectful staff.',
          tags: const ['clean_lab', 'fast_results'],
          createdAt: DateTime(2026, 11, 3),
          helpfulCount: 6,
        ),
      ],
    ),
    LabModel(
      id: 'lab_4',
      nameAr: 'معامل ألفا — المعادي',
      nameEn: 'Alfa Laboratories — Maadi',
      cityAr: 'القاهرة',
      cityEn: 'Cairo',
      addressAr: 'شارع 9، المعادي، القاهرة',
      addressEn: 'Street 9, Maadi, Cairo',
      distanceKm: 2.1,
      workingHoursAr: 'يوميًا: 7:00 ص - 11:30 م',
      workingHoursEn: 'Daily: 7:00 AM - 11:30 PM',
      phone: '16191',
      isOpenNow: true,
      hasHomeSample: true,
      homeSampleFeeEgp: 60,
      isPartner: true,
      discountPercent: 30,
      promoCode: 'LUPUS30',
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_5',
          reviewerNameAr: 'رنا ح.',
          reviewerNameEn: 'Rana H.',
          rating: 5,
          commentAr: 'أعلى خصم 30% لمرضى الذئبة ونتائج دقيقة جدًا.',
          commentEn: 'Best 30% lupus partner discount and super reliable results.',
          tags: const ['honored_discount', 'clean_lab', 'fast_results'],
          createdAt: DateTime(2026, 11, 19),
          helpfulCount: 13,
        ),
      ],
    ),
    LabModel(
      id: 'lab_5',
      nameAr: 'معامل سبيد لاب — المهندسين',
      nameEn: 'Speed Lab — Mohandessin',
      cityAr: 'الجيزة',
      cityEn: 'Giza',
      addressAr: 'شارع جامعة الدول العربية، المهندسين، الجيزة',
      addressEn: 'Gamaet El-Dewal St., Mohandessin, Giza',
      distanceKm: 2.8,
      workingHoursAr: 'يوميًا: 8:00 ص - 10:00 م',
      workingHoursEn: 'Daily: 8:00 AM - 10:00 PM',
      phone: '16503',
      isOpenNow: true,
      hasHomeSample: true,
      homeSampleFeeEgp: 50,
      isPartner: true,
      discountPercent: 20,
      promoCode: 'LUPUS20',
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_6',
          reviewerNameAr: 'ياسمين ن.',
          reviewerNameEn: 'Yasmine N.',
          rating: 5,
          commentAr: 'سريع جدًا في تسليم التحاليل الدورية للكلى والدم.',
          commentEn: 'Very fast delivery for routine kidney and blood panels.',
          tags: const ['fast_results', 'gentle_draw'],
          createdAt: DateTime(2026, 11, 10),
          helpfulCount: 8,
        ),
      ],
    ),
    LabModel(
      id: 'lab_6',
      nameAr: 'معامل حسام — سموحة',
      nameEn: 'Hossam Labs — Smouha',
      cityAr: 'الإسكندرية',
      cityEn: 'Alexandria',
      addressAr: 'شارع فوزي معاذ، سموحة، الإسكندرية',
      addressEn: 'Fawzy Moaz St., Smouha, Alexandria',
      distanceKm: 3.4,
      workingHoursAr: 'يوميًا: 8:00 ص - 11:00 م',
      workingHoursEn: 'Daily: 8:00 AM - 11:00 PM',
      phone: '034298765',
      isOpenNow: true,
      hasHomeSample: true,
      homeSampleFeeEgp: 45,
      isPartner: true,
      discountPercent: 25,
      promoCode: 'LUPUS25',
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_7',
          reviewerNameAr: 'فرح م.',
          reviewerNameEn: 'Farah M.',
          rating: 5,
          commentAr: 'تعامل ممتاز وخصم حقيقي 25% وسحب بدون ألم.',
          commentEn: 'Wonderful care, genuine 25% discount, painless draw.',
          tags: const ['honored_discount', 'gentle_draw'],
          createdAt: DateTime(2026, 11, 16),
          helpfulCount: 7,
        ),
      ],
    ),
    LabModel(
      id: 'lab_7',
      nameAr: 'معامل المنصورة التخصصية',
      nameEn: 'Mansoura Specialty Labs',
      cityAr: 'المنصورة',
      cityEn: 'Mansoura',
      addressAr: 'شارع الجمهورية، أمام جامعة المنصورة',
      addressEn: 'El-Gomhouria St., opposite Mansoura University',
      distanceKm: 1.5,
      workingHoursAr: 'السبت - الخميس: 8:00 ص - 10:00 م',
      workingHoursEn: 'Sat - Thu: 8:00 AM - 10:00 PM',
      phone: '0502267890',
      isOpenNow: false,
      hasHomeSample: true,
      homeSampleFeeEgp: 35,
      isPartner: false,
      discountPercent: 0,
      tests: _standardLupusTests,
      reviews: [
        LabReviewModel(
          id: 'lrev_8',
          reviewerNameAr: 'إسراء ط.',
          reviewerNameEn: 'Esraa T.',
          rating: 4,
          commentAr: 'معمل موثوق ونتائجه دقيقة جدًا.',
          commentEn: 'Trustworthy lab with very accurate results.',
          tags: const ['clean_lab'],
          createdAt: DateTime(2026, 10, 30),
          helpfulCount: 4,
        ),
      ],
    ),
  ];
}
