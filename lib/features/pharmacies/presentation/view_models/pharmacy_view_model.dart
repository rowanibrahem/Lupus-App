import 'package:flutter/material.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_chat_message_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_reservation_model.dart';
import 'package:uuid/uuid.dart';

enum PharmacyQuickFilter {
  all,
  openNow,
  open24Hours,
  hasDelivery,
  lupusMeds,
}

enum PharmacySortMode {
  nearest,
  topRated,
}

class PharmacyViewModel extends ChangeNotifier {
  PharmacyViewModel._() {
    _pharmacies.addAll(_seedPharmacies);
    _seedInitialOrdersAndChats();
  }

  static final PharmacyViewModel instance = PharmacyViewModel._();

  final Uuid _uuid = const Uuid();

  String _searchQuery = '';
  String? _selectedAreaAr; // null means All Areas
  PharmacyQuickFilter _quickFilter = PharmacyQuickFilter.all;
  PharmacySortMode _sortMode = PharmacySortMode.nearest;

  String _activePharmacyId = 'ph_1';
  final List<PharmacyModel> _pharmacies = [];
  final List<PharmacyReservationModel> _reservations = [];
  final Map<String, List<PharmacyChatMessageModel>> _chatThreads = {};
  final Set<String> _typingPharmacyIds = {};

  void _seedInitialOrdersAndChats() {
    final now = DateTime.now();
    _reservations.addAll([
      PharmacyReservationModel(
        id: 'ord_seed_1',
        pharmacyId: 'ph_1',
        pharmacyNameAr: 'صيدلية الشفاء التخصصية',
        pharmacyNameEn: 'Al-Shifa Specialty Pharmacy',
        medicineId: 'm_101',
        medicineNameAr: 'بلاكونيل (هيدروكسي كلوروكوين)',
        medicineNameEn: 'Plaquenil (Hydroxychloroquine)',
        strength: '200 mg • 60 قرص',
        quantity: 1,
        unitPriceEgp: 185,
        deliveryFeeEgp: 15,
        fulfillment: ReservationFulfillment.delivery,
        status: ReservationStatus.pending,
        deliveryAddress: 'شارع النحاس، عمارة 14، طنطا',
        notes: 'برجاء التأكد من تاريخ الصلاحية وإرسال الفاتورة.',
        createdAt: now.subtract(const Duration(minutes: 25)),
        patientName: 'مريم أحمد',
      ),
      PharmacyReservationModel(
        id: 'ord_seed_2',
        pharmacyId: 'ph_1',
        pharmacyNameAr: 'صيدلية الشفاء التخصصية',
        pharmacyNameEn: 'Al-Shifa Specialty Pharmacy',
        medicineId: 'rx_order',
        medicineNameAr: 'طلب صرف روشتة طبية',
        medicineNameEn: 'Prescription Order',
        strength: 'روشتة د. أحمد المنصوري',
        quantity: 1,
        unitPriceEgp: 0,
        deliveryFeeEgp: 15,
        fulfillment: ReservationFulfillment.pickup,
        status: ReservationStatus.pending,
        notes: 'محتاجة أعرف لو كل الأدوية في الروشتة متوفرة وسعرها كام.',
        createdAt: now.subtract(const Duration(hours: 1)),
        patientName: 'سارة محمود',
        prescriptionFileName: 'prescription_lupus_nov2026.jpg',
      ),
    ]);

    _chatThreads['ph_1'] = [
      PharmacyChatMessageModel(
        id: 'chat_seed_1',
        text:
            'أهلاً بكِ في صيدلية الشفاء التخصصية 💜\nأنا د. سارة المنياوي، كيف أقدر أساعدك النهاردة بخصوص أدويتك أو توافرها؟',
        isFromUser: false,
        sentAt: now.subtract(const Duration(minutes: 40)),
      ),
      PharmacyChatMessageModel(
        id: 'chat_seed_2',
        text: 'مساء الخير يا دكتورة، هل بلاكونيل 200 متوفر النهاردة وفيه توصيل؟',
        isFromUser: true,
        sentAt: now.subtract(const Duration(minutes: 15)),
      ),
    ];
  }

  String get activePharmacyId => _activePharmacyId;

  PharmacyModel get myPharmacy =>
      getById(_activePharmacyId) ?? _pharmacies.first;

  List<PharmacyReservationModel> ordersForPharmacy(String pharmacyId) =>
      _reservations.where((r) => r.pharmacyId == pharmacyId).toList();

  void registerOrUpdatePharmacy({
    required String name,
    required String phone,
    required String address,
  }) {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    final trimmedAddress = address.trim();
    if (trimmedName.isEmpty && trimmedPhone.isEmpty && trimmedAddress.isEmpty) {
      return;
    }
    final current = myPharmacy;
    updatePharmacyProfile(
      current.copyWith(
        nameAr: trimmedName.isNotEmpty ? trimmedName : current.nameAr,
        nameEn: trimmedName.isNotEmpty ? trimmedName : current.nameEn,
        phone: trimmedPhone.isNotEmpty ? trimmedPhone : current.phone,
        addressAr: trimmedAddress.isNotEmpty ? trimmedAddress : current.addressAr,
        addressEn: trimmedAddress.isNotEmpty ? trimmedAddress : current.addressEn,
      ),
    );
  }

  void updatePharmacyProfile(PharmacyModel updated) {
    final idx = _pharmacies.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _pharmacies[idx] = updated;
    } else {
      _pharmacies.insert(0, updated);
    }
    _activePharmacyId = updated.id;
    notifyListeners();
  }

  void addOrUpdateMedicine(PharmacyMedicineModel medicine) {
    final pharmacy = myPharmacy;
    final meds = List<PharmacyMedicineModel>.from(pharmacy.medicines);
    final idx = meds.indexWhere((m) => m.id == medicine.id);
    if (idx != -1) {
      meds[idx] = medicine;
    } else {
      meds.insert(0, medicine);
    }
    updatePharmacyProfile(pharmacy.copyWith(medicines: meds));
  }

  void deleteMedicine(String medicineId) {
    final pharmacy = myPharmacy;
    final meds = pharmacy.medicines.where((m) => m.id != medicineId).toList();
    updatePharmacyProfile(pharmacy.copyWith(medicines: meds));
  }

  void updateMedicineAvailability(
    String medicineId,
    MedicineAvailability availability,
  ) {
    final pharmacy = myPharmacy;
    final meds = pharmacy.medicines.map((m) {
      if (m.id == medicineId) return m.copyWith(availability: availability);
      return m;
    }).toList();
    updatePharmacyProfile(pharmacy.copyWith(medicines: meds));
  }

  PharmacyReservationModel submitPrescriptionOrder({
    required PharmacyModel pharmacy,
    required String fileName,
    required ReservationFulfillment fulfillment,
    String? deliveryAddress,
    String? notes,
    String patientName = 'مريم أحمد',
  }) {
    final order = PharmacyReservationModel(
      id: _uuid.v4(),
      pharmacyId: pharmacy.id,
      pharmacyNameAr: pharmacy.nameAr,
      pharmacyNameEn: pharmacy.nameEn,
      medicineId: 'rx_${DateTime.now().millisecondsSinceEpoch}',
      medicineNameAr: 'طلب صرف روشتة طبية',
      medicineNameEn: 'Medical Prescription Order',
      strength: fileName,
      quantity: 1,
      unitPriceEgp: 0,
      deliveryFeeEgp: pharmacy.deliveryFeeEgp,
      fulfillment: fulfillment,
      status: ReservationStatus.pending,
      deliveryAddress: deliveryAddress?.trim().isEmpty == true
          ? null
          : deliveryAddress?.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      createdAt: DateTime.now(),
      patientName: patientName,
      prescriptionFileName: fileName,
    );
    _reservations.insert(0, order);
    notifyListeners();
    return order;
  }

  void updateOrderStatus(
    String orderId,
    ReservationStatus status, {
    double? totalUnitPrice,
    String? pharmacistReply,
    String? suggestedAlternative,
  }) {
    final idx = _reservations.indexWhere((r) => r.id == orderId);
    if (idx == -1) return;
    _reservations[idx] = _reservations[idx].copyWith(
      status: status,
      unitPriceEgp: totalUnitPrice,
      pharmacistReply: pharmacistReply,
      suggestedAlternative: suggestedAlternative,
    );
    notifyListeners();
  }

  void sendPharmacistReply({
    required String pharmacyId,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _chatThreads.putIfAbsent(pharmacyId, () => []);
    _chatThreads[pharmacyId]!.add(
      PharmacyChatMessageModel(
        id: _uuid.v4(),
        text: trimmed,
        isFromUser: false,
        sentAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  String get searchQuery => _searchQuery;
  String? get selectedAreaAr => _selectedAreaAr;
  PharmacyQuickFilter get quickFilter => _quickFilter;
  PharmacySortMode get sortMode => _sortMode;
  List<PharmacyReservationModel> get reservations =>
      List.unmodifiable(_reservations);

  bool isTyping(String pharmacyId) => _typingPharmacyIds.contains(pharmacyId);

  List<({String ar, String en})> get availableAreas => const [
        (ar: 'طنطا', en: 'Tanta'),
        (ar: 'القاهرة', en: 'Cairo'),
        (ar: 'الجيزة', en: 'Giza'),
        (ar: 'الإسكندرية', en: 'Alexandria'),
      ];

  String selectedAreaLabel(bool isArabic, String allLabel) {
    if (_selectedAreaAr == null) return allLabel;
    final match = availableAreas.where((a) => a.ar == _selectedAreaAr);
    if (match.isEmpty) return _selectedAreaAr!;
    return isArabic ? match.first.ar : match.first.en;
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedArea(String? areaAr) {
    if (_selectedAreaAr == areaAr) return;
    _selectedAreaAr = areaAr;
    notifyListeners();
  }

  void setQuickFilter(PharmacyQuickFilter filter) {
    if (_quickFilter == filter) return;
    _quickFilter = filter;
    notifyListeners();
  }

  void setSortMode(PharmacySortMode mode) {
    if (_sortMode == mode) return;
    _sortMode = mode;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedAreaAr = null;
    _quickFilter = PharmacyQuickFilter.all;
    _sortMode = PharmacySortMode.nearest;
    notifyListeners();
  }

  List<PharmacyModel> get allPharmacies => List.unmodifiable(_pharmacies);

  PharmacyModel? getById(String id) {
    for (final p in _pharmacies) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<PharmacyModel> get filteredPharmacies {
    final q = _searchQuery.trim().toLowerCase();
    final list = _pharmacies.where((p) {
      if (_selectedAreaAr != null && p.areaAr != _selectedAreaAr) {
        return false;
      }
      switch (_quickFilter) {
        case PharmacyQuickFilter.all:
          break;
        case PharmacyQuickFilter.openNow:
          if (!p.isOpenNow) return false;
        case PharmacyQuickFilter.open24Hours:
          if (!p.is24Hours) return false;
        case PharmacyQuickFilter.hasDelivery:
          if (!p.hasDelivery) return false;
        case PharmacyQuickFilter.lupusMeds:
          if (!p.hasLupusCoreMedsAvailable) return false;
      }
      if (q.isNotEmpty) {
        final matchesPharmacy = p.nameAr.toLowerCase().contains(q) ||
            p.nameEn.toLowerCase().contains(q) ||
            p.areaAr.toLowerCase().contains(q) ||
            p.areaEn.toLowerCase().contains(q) ||
            p.addressAr.toLowerCase().contains(q) ||
            p.addressEn.toLowerCase().contains(q);
        final matchesMed = p.medicines.any((m) => m.matchesQuery(q));
        return matchesPharmacy || matchesMed;
      }
      return true;
    }).toList();

    switch (_sortMode) {
      case PharmacySortMode.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case PharmacySortMode.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  // ── Reservations ──────────────────────────────────────────────────────────

  PharmacyReservationModel reserveMedicine({
    required PharmacyModel pharmacy,
    required PharmacyMedicineModel medicine,
    required int quantity,
    required ReservationFulfillment fulfillment,
    String? deliveryAddress,
    String? notes,
  }) {
    final reservation = PharmacyReservationModel(
      id: _uuid.v4(),
      pharmacyId: pharmacy.id,
      pharmacyNameAr: pharmacy.nameAr,
      pharmacyNameEn: pharmacy.nameEn,
      medicineId: medicine.id,
      medicineNameAr: medicine.nameAr,
      medicineNameEn: medicine.nameEn,
      strength: medicine.strength,
      quantity: quantity,
      unitPriceEgp: medicine.priceEgp,
      deliveryFeeEgp: pharmacy.deliveryFeeEgp,
      fulfillment: fulfillment,
      status: ReservationStatus.confirmed,
      deliveryAddress: deliveryAddress?.trim().isEmpty == true
          ? null
          : deliveryAddress?.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      createdAt: DateTime.now(),
    );
    _reservations.insert(0, reservation);
    notifyListeners();
    return reservation;
  }

  void cancelReservation(String reservationId) {
    _reservations.removeWhere((r) => r.id == reservationId);
    notifyListeners();
  }

  // ── Pharmacist Chat ───────────────────────────────────────────────────────

  List<PharmacyChatMessageModel> messagesForPharmacy(
    PharmacyModel pharmacy, {
    required bool isArabic,
  }) {
    final existing = _chatThreads[pharmacy.id];
    if (existing != null) return List.unmodifiable(existing);

    final welcomeText = isArabic
        ? 'أهلاً بكِ في ${pharmacy.nameAr} 💜\nأنا ${pharmacy.pharmacistNameAr}، كيف أقدر أساعدك النهاردة بخصوص أدويتك أو توافرها؟'
        : 'Welcome to ${pharmacy.nameEn} 💜\nI am ${pharmacy.pharmacistNameEn}. How can I help you today with your medications or stock availability?';

    final thread = [
      PharmacyChatMessageModel(
        id: _uuid.v4(),
        text: welcomeText,
        isFromUser: false,
        sentAt: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    ];
    _chatThreads[pharmacy.id] = thread;
    return List.unmodifiable(thread);
  }

  Future<void> sendChatMessage({
    required PharmacyModel pharmacy,
    required String text,
    required bool isArabic,
    PharmacyMedicineModel? attachedMedicine,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    // Ensure thread exists
    messagesForPharmacy(pharmacy, isArabic: isArabic);

    final userMsg = PharmacyChatMessageModel(
      id: _uuid.v4(),
      text: trimmed,
      isFromUser: true,
      sentAt: DateTime.now(),
      attachedMedicine: attachedMedicine,
    );
    _chatThreads[pharmacy.id]!.add(userMsg);
    _typingPharmacyIds.add(pharmacy.id);
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 650));

    final replyText = _buildSmartPharmacistReply(
      pharmacy: pharmacy,
      userText: trimmed,
      isArabic: isArabic,
      attachedMedicine: attachedMedicine,
    );

    _typingPharmacyIds.remove(pharmacy.id);
    _chatThreads[pharmacy.id]!.add(
      PharmacyChatMessageModel(
        id: _uuid.v4(),
        text: replyText,
        isFromUser: false,
        sentAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  String _buildSmartPharmacistReply({
    required PharmacyModel pharmacy,
    required String userText,
    required bool isArabic,
    PharmacyMedicineModel? attachedMedicine,
  }) {
    final lower = userText.toLowerCase();

    // 1. Check if asking about a specific medicine (attached or mentioned)
    PharmacyMedicineModel? targetMed = attachedMedicine;
    if (targetMed == null) {
      for (final m in pharmacy.medicines) {
        if (lower.contains(m.nameAr.toLowerCase()) ||
            lower.contains(m.nameEn.toLowerCase()) ||
            lower.contains(m.scientificName.toLowerCase())) {
          targetMed = m;
          break;
        }
      }
    }

    if (targetMed != null) {
      final name = targetMed.displayName(isArabic);
      final price = '${targetMed.priceEgp.toStringAsFixed(0)} ${isArabic ? 'ج.م' : 'EGP'}';
      switch (targetMed.availability) {
        case MedicineAvailability.inStock:
          return isArabic
              ? 'نعم، دواء "$name" (${targetMed.strength}) متوفر حاليًا عندنا بسعر $price ✅\nيمكنك حجزه مباشرة من صفحة الصيدلية للاستلام أو التوصيل (${pharmacy.deliveryEtaAr}).'
              : 'Yes! "$name" (${targetMed.strength}) is currently in stock for $price ✅\nYou can reserve it directly from our pharmacy page for pickup or delivery (${pharmacy.deliveryEtaEn}).';
        case MedicineAvailability.lowStock:
          return isArabic
              ? 'دواء "$name" (${targetMed.strength}) متوفر منه كمية محدودة حاليًا بسعر $price ⚠️\nأنصحك بحجزه الآن من صفحة الصيدلية لضمان توافره لكِ.'
              : '"$name" (${targetMed.strength}) has limited stock remaining at $price ⚠️\nI recommend reserving it now from our page so we hold it for you.';
        case MedicineAvailability.outOfStock:
          final alt = targetMed.displayAlternative(isArabic);
          if (alt != null) {
            return isArabic
                ? 'للأسف "$name" غير متوفر حاليًا ❌ لكن متوفر لدينا البديل بنفس المادة الفعالة: "$alt".\nهل تحبين أن أحجز لكِ البديل أو أتواصل معك فور توافره؟'
                : 'Unfortunately "$name" is currently out of stock ❌, but we have the same-ingredient alternative: "$alt".\nWould you like me to reserve the alternative or notify you once restocked?';
          }
          return isArabic
              ? 'للأسف "$name" غير متوفر حاليًا ❌ ويمكننا طلبه لكِ خلال 24 ساعة. هل تودين تسجيل طلب توفير؟'
              : 'Unfortunately "$name" is currently out of stock ❌. We can order it within 24 hours — would you like us to request it for you?';
      }
    }

    // 2. Delivery inquiry
    if (lower.contains('توصيل') ||
        lower.contains('دليفري') ||
        lower.contains('delivery')) {
      if (pharmacy.hasDelivery) {
        final fee = pharmacy.deliveryFeeEgp == 0
            ? (isArabic ? 'مجانًا' : 'free')
            : '${pharmacy.deliveryFeeEgp.toStringAsFixed(0)} ${isArabic ? 'ج.م' : 'EGP'}';
        return isArabic
            ? 'نعم، نوفر توصيل سريع للمنزل خلال ${pharmacy.deliveryEtaAr} برسوم $fee 🚚\nفقط احجزي الدواء من صفحة الصيدلية أو اكتبي اسم الدواء هنا.'
            : 'Yes, we offer home delivery within ${pharmacy.deliveryEtaEn} (delivery fee: $fee) 🚚\nSimply reserve the medicine from our page or share its name here.';
      }
      return isArabic
          ? 'حاليًا الاستلام متاح من فرع الصيدلية مباشرة (${pharmacy.addressAr}) خلال ساعات العمل: ${pharmacy.workingHoursAr}.'
          : 'Currently, in-store pickup is available at ${pharmacy.addressEn} during working hours: ${pharmacy.workingHoursEn}.';
    }

    // 3. Lupus drug interactions inquiry
    if (lower.contains('تعارض') ||
        lower.contains('الذئبة') ||
        lower.contains('interaction') ||
        lower.contains('lupus')) {
      return isArabic
          ? 'سؤال مهم جدًا 💜 لمريضات الذئبة نُراجع دائمًا التعارضات مع الهيدروكسي كلوروكوين والكورتيزون ومثبطات المناعة، ونتجنب المسكنات القوية بدون استشارة طبيب الروماتيزم.\nاكتبي لي أسماء الأدوية اللي بتاخديها وهراجعها معاكِ فورًا.'
          : 'Great question 💜 For lupus patients, we always check interactions with Hydroxychloroquine, steroids, and immunosuppressants, and avoid certain NSAIDs without rheumatologist guidance.\nShare your medication names and I will review them right away.';
    }

    // 4. Price / alternative inquiry
    if (lower.contains('سعر') ||
        lower.contains('بديل') ||
        lower.contains('price') ||
        lower.contains('alternative')) {
      return isArabic
          ? 'اكتبي لي اسم الدواء أو اختاريه من زر «من أدويتي» بالأسفل، وسأبلغك فورًا بالسعر الدقيق وأفضل البدائل المتوفرة بنفس المادة الفعالة.'
          : 'Please share the medicine name (or tap "From My Meds" below), and I will immediately share the exact price and available same-ingredient alternatives.';
    }

    // 5. Generic helpful reply
    return isArabic
        ? 'تحت أمرك 💜 اكتبي لي اسم الدواء أو الجرعة المطلوبة (أو اختاريه من «من أدويتي»)، وسأتحقق لكِ من توافره في ${pharmacy.nameAr} فورًا.'
        : 'Happy to help 💜 Share the medicine name or strength (or pick one via "From My Meds"), and I will check availability at ${pharmacy.nameEn} right away.';
  }

  // ── Seed Data ─────────────────────────────────────────────────────────────

  static final List<PharmacyModel> _seedPharmacies = [
    PharmacyModel(
      id: 'ph_1',
      nameAr: 'صيدلية الشفاء التخصصية',
      nameEn: 'Al-Shifa Specialty Pharmacy',
      pharmacistNameAr: 'د. سارة المنياوي',
      pharmacistNameEn: 'Dr. Sara El-Meniawy',
      areaAr: 'طنطا',
      areaEn: 'Tanta',
      addressAr: 'شارع البحر الرئيسي، أمام مستشفى الجامعة، طنطا',
      addressEn: 'El-Bahr St., in front of University Hospital, Tanta',
      distanceKm: 0.6,
      rating: 4.9,
      reviewsCount: 214,
      isOpenNow: true,
      is24Hours: true,
      hasDelivery: true,
      deliveryFeeEgp: 15,
      deliveryEtaAr: '20 - 30 دقيقة',
      deliveryEtaEn: '20 - 30 mins',
      workingHoursAr: 'مفتوح 24 ساعة يوميًا',
      workingHoursEn: 'Open 24 hours daily',
      phone: '0403312450',
      isLupusPartner: true,
      lupusDiscountPercent: 10,
      medicines: const [
        PharmacyMedicineModel(
          id: 'm_101',
          nameAr: 'بلاكونيل (هيدروكسي كلوروكوين)',
          nameEn: 'Plaquenil (Hydroxychloroquine)',
          scientificName: 'Hydroxychloroquine Sulfate',
          strength: '200 mg • 60 قرص',
          priceEgp: 185,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_102',
          nameAr: 'هوستاكورتين (بريدنيزولون)',
          nameEn: 'Hostacortin (Prednisolone)',
          scientificName: 'Prednisolone',
          strength: '5 mg • 30 قرص',
          priceEgp: 42,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_103',
          nameAr: 'إميوران (أزاثيوبرين)',
          nameEn: 'Imuran (Azathioprine)',
          scientificName: 'Azathioprine',
          strength: '50 mg • 100 قرص',
          priceEgp: 320,
          availability: MedicineAvailability.lowStock,
          category: PharmacyMedicineCategory.immunosuppressant,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_104',
          nameAr: 'واقي شمس طبي واسع الطيف SPF 50+',
          nameEn: 'Medical Broad-Spectrum Sunscreen SPF 50+',
          scientificName: 'Photoprotective UVA/UVB Cream',
          strength: '50 ml',
          priceEgp: 460,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.supplements,
        ),
        PharmacyMedicineModel(
          id: 'm_105',
          nameAr: 'فيتامين د3 + كالسيوم',
          nameEn: 'Vitamin D3 + Calcium',
          scientificName: 'Cholecalciferol + Calcium Carbonate',
          strength: '1000 IU • 30 قرص',
          priceEgp: 95,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.supplements,
        ),
        PharmacyMedicineModel(
          id: 'm_106',
          nameAr: 'سيلسيبت (ميكوفينولات)',
          nameEn: 'CellCept (Mycophenolate)',
          scientificName: 'Mycophenolate Mofetil',
          strength: '500 mg • 50 قرص',
          priceEgp: 1150,
          availability: MedicineAvailability.outOfStock,
          category: PharmacyMedicineCategory.immunosuppressant,
          requiresPrescription: true,
          alternativeAr: 'مايكوفين 500 ملغ (متوفر)',
          alternativeEn: 'Mycophen 500 mg (In Stock)',
        ),
      ],
    ),
    PharmacyModel(
      id: 'ph_2',
      nameAr: 'صيدلية النور كير',
      nameEn: 'Al-Nour Care Pharmacy',
      pharmacistNameAr: 'د. كريم عبد الرحمن',
      pharmacistNameEn: 'Dr. Karim Abdelrahman',
      areaAr: 'طنطا',
      areaEn: 'Tanta',
      addressAr: 'شارع النادي، بجوار مول طنطا، طنطا',
      addressEn: 'El-Nady St., beside Tanta Mall, Tanta',
      distanceKm: 1.4,
      rating: 4.7,
      reviewsCount: 158,
      isOpenNow: true,
      is24Hours: false,
      hasDelivery: true,
      deliveryFeeEgp: 0,
      deliveryEtaAr: '25 - 40 دقيقة',
      deliveryEtaEn: '25 - 40 mins',
      workingHoursAr: '9:00 ص - 1:00 ص',
      workingHoursEn: '9:00 AM - 1:00 AM',
      phone: '0403358910',
      isLupusPartner: true,
      medicines: const [
        PharmacyMedicineModel(
          id: 'm_201',
          nameAr: 'هيدروكوين (هيدروكسي كلوروكوين)',
          nameEn: 'Hydroquine (Hydroxychloroquine)',
          scientificName: 'Hydroxychloroquine Sulfate',
          strength: '200 mg • 20 قرص',
          priceEgp: 78,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_202',
          nameAr: 'سولوبريد (بريدنيزولون)',
          nameEn: 'Solupred (Prednisolone)',
          scientificName: 'Prednisolone',
          strength: '20 mg • 20 قرص',
          priceEgp: 86,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_203',
          nameAr: 'ميثوتريكسات أقراص',
          nameEn: 'Methotrexate Tablets',
          scientificName: 'Methotrexate',
          strength: '2.5 mg • 50 قرص',
          priceEgp: 110,
          availability: MedicineAvailability.lowStock,
          category: PharmacyMedicineCategory.immunosuppressant,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_204',
          nameAr: 'حمض الفوليك',
          nameEn: 'Folic Acid',
          scientificName: 'Folic Acid',
          strength: '5 mg • 20 قرص',
          priceEgp: 22,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.supplements,
        ),
        PharmacyMedicineModel(
          id: 'm_205',
          nameAr: 'بنادول أدفانس (باراسيتامول)',
          nameEn: 'Panadol Advance (Paracetamol)',
          scientificName: 'Paracetamol',
          strength: '500 mg • 24 قرص',
          priceEgp: 48,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.painRelief,
        ),
      ],
    ),
    PharmacyModel(
      id: 'ph_3',
      nameAr: 'صيدلية الحياة الحديثة',
      nameEn: 'Al-Hayat Modern Pharmacy',
      pharmacistNameAr: 'د. ندى الشافعي',
      pharmacistNameEn: 'Dr. Nada El-Shafei',
      areaAr: 'القاهرة',
      areaEn: 'Cairo',
      addressAr: 'شارع 9، المعادي، القاهرة',
      addressEn: 'Street 9, Maadi, Cairo',
      distanceKm: 2.3,
      rating: 4.8,
      reviewsCount: 342,
      isOpenNow: true,
      is24Hours: true,
      hasDelivery: true,
      deliveryFeeEgp: 20,
      deliveryEtaAr: '30 - 45 دقيقة',
      deliveryEtaEn: '30 - 45 mins',
      workingHoursAr: 'مفتوح 24 ساعة يوميًا',
      workingHoursEn: 'Open 24 hours daily',
      phone: '0223594412',
      isLupusPartner: true,
      medicines: const [
        PharmacyMedicineModel(
          id: 'm_301',
          nameAr: 'بلاكونيل (هيدروكسي كلوروكوين)',
          nameEn: 'Plaquenil (Hydroxychloroquine)',
          scientificName: 'Hydroxychloroquine Sulfate',
          strength: '200 mg • 60 قرص',
          priceEgp: 185,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_302',
          nameAr: 'سيلسيبت (ميكوفينولات)',
          nameEn: 'CellCept (Mycophenolate)',
          scientificName: 'Mycophenolate Mofetil',
          strength: '500 mg • 50 قرص',
          priceEgp: 1150,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.immunosuppressant,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_303',
          nameAr: 'أوميجا 3 بلس',
          nameEn: 'Omega-3 Plus',
          scientificName: 'EPA / DHA Fish Oil',
          strength: '1000 mg • 30 كبسولة',
          priceEgp: 135,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.supplements,
        ),
        PharmacyMedicineModel(
          id: 'm_304',
          nameAr: 'واقي شمس لاروش بوزيه SPF 50+',
          nameEn: 'La Roche-Posay Anthelios SPF 50+',
          scientificName: 'Broad-Spectrum UV Protection',
          strength: '50 ml',
          priceEgp: 790,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.supplements,
        ),
      ],
    ),
    PharmacyModel(
      id: 'ph_4',
      nameAr: 'صيدلية الأمل والرحمة',
      nameEn: 'Al-Amal & Rahma Pharmacy',
      pharmacistNameAr: 'د. أحمد فؤاد',
      pharmacistNameEn: 'Dr. Ahmed Fouad',
      areaAr: 'الجيزة',
      areaEn: 'Giza',
      addressAr: 'شارع التحرير، الدقي، الجيزة',
      addressEn: 'El-Tahrir St., Dokki, Giza',
      distanceKm: 3.1,
      rating: 4.6,
      reviewsCount: 97,
      isOpenNow: true,
      is24Hours: false,
      hasDelivery: true,
      deliveryFeeEgp: 15,
      deliveryEtaAr: '35 - 50 دقيقة',
      deliveryEtaEn: '35 - 50 mins',
      workingHoursAr: '8:00 ص - 12:00 ص',
      workingHoursEn: '8:00 AM - 12:00 AM',
      phone: '0237601189',
      isLupusPartner: false,
      medicines: const [
        PharmacyMedicineModel(
          id: 'm_401',
          nameAr: 'هوستاكورتين (بريدنيزولون)',
          nameEn: 'Hostacortin (Prednisolone)',
          scientificName: 'Prednisolone',
          strength: '5 mg • 30 قرص',
          priceEgp: 42,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_402',
          nameAr: 'بلاكونيل (هيدروكسي كلوروكوين)',
          nameEn: 'Plaquenil (Hydroxychloroquine)',
          scientificName: 'Hydroxychloroquine Sulfate',
          strength: '200 mg • 60 قرص',
          priceEgp: 185,
          availability: MedicineAvailability.outOfStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
          alternativeAr: 'هيدروكوين 200 ملغ (متوفر)',
          alternativeEn: 'Hydroquine 200 mg (In Stock)',
        ),
        PharmacyMedicineModel(
          id: 'm_403',
          nameAr: 'سيليبريكس (سيليكوكسيب)',
          nameEn: 'Celebrex (Celecoxib)',
          scientificName: 'Celecoxib',
          strength: '200 mg • 10 كبسولات',
          priceEgp: 140,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.painRelief,
          requiresPrescription: true,
        ),
      ],
    ),
    PharmacyModel(
      id: 'ph_5',
      nameAr: 'صيدلية الإسكندرية للرعاية',
      nameEn: 'Alexandria Care Pharmacy',
      pharmacistNameAr: 'د. مريم حسني',
      pharmacistNameEn: 'Dr. Mariam Hosny',
      areaAr: 'الإسكندرية',
      areaEn: 'Alexandria',
      addressAr: 'شارع فوزي معاذ، سموحة، الإسكندرية',
      addressEn: 'Fawzy Moaz St., Smouha, Alexandria',
      distanceKm: 4.5,
      rating: 4.9,
      reviewsCount: 189,
      isOpenNow: false,
      is24Hours: false,
      hasDelivery: true,
      deliveryFeeEgp: 10,
      deliveryEtaAr: '30 - 45 دقيقة',
      deliveryEtaEn: '30 - 45 mins',
      workingHoursAr: '9:00 ص - 11:00 م',
      workingHoursEn: '9:00 AM - 11:00 PM',
      phone: '034287654',
      isLupusPartner: true,
      medicines: const [
        PharmacyMedicineModel(
          id: 'm_501',
          nameAr: 'بلاكونيل (هيدروكسي كلوروكوين)',
          nameEn: 'Plaquenil (Hydroxychloroquine)',
          scientificName: 'Hydroxychloroquine Sulfate',
          strength: '200 mg • 60 قرص',
          priceEgp: 185,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.lupusCore,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_502',
          nameAr: 'إميوران (أزاثيوبرين)',
          nameEn: 'Imuran (Azathioprine)',
          scientificName: 'Azathioprine',
          strength: '50 mg • 100 قرص',
          priceEgp: 320,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.immunosuppressant,
          requiresPrescription: true,
        ),
        PharmacyMedicineModel(
          id: 'm_503',
          nameAr: 'فيتامين د3 5000 وحدة',
          nameEn: 'Vitamin D3 5000 IU',
          scientificName: 'Cholecalciferol',
          strength: '5000 IU • 30 كبسولة',
          priceEgp: 115,
          availability: MedicineAvailability.inStock,
          category: PharmacyMedicineCategory.supplements,
        ),
      ],
    ),
  ];
}
