import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:lupus_app/features/medications/presentation/view_models/medication_view_model.dart';

class DoctorPortalState {
  final bool isAvailable;
  final DoctorProfileInfo profile;
  final DoctorPricingSchedule pricingSchedule;
  final List<DoctorBookingItem> bookings;
  final Map<String, PatientProfileSummary> patients;
  final List<PatientInquiryItem> inquiries;
  final Map<String, List<DoctorChatMessage>> chats;
  final List<DoctorReviewItem> reviews;

  const DoctorPortalState({
    this.isAvailable = true,
    required this.profile,
    required this.pricingSchedule,
    required this.bookings,
    required this.patients,
    required this.inquiries,
    required this.chats,
    required this.reviews,
  });

  int get todayBookingsCount => bookings
      .where((b) =>
          b.isToday &&
          (b.status == BookingStatus.pending ||
              b.status == BookingStatus.confirmed))
      .length;

  int get pendingInquiriesCount =>
      inquiries.where((i) => !i.isAnswered).length;

  DoctorPortalState copyWith({
    bool? isAvailable,
    DoctorProfileInfo? profile,
    DoctorPricingSchedule? pricingSchedule,
    List<DoctorBookingItem>? bookings,
    Map<String, PatientProfileSummary>? patients,
    List<PatientInquiryItem>? inquiries,
    Map<String, List<DoctorChatMessage>>? chats,
    List<DoctorReviewItem>? reviews,
  }) {
    return DoctorPortalState(
      isAvailable: isAvailable ?? this.isAvailable,
      profile: profile ?? this.profile,
      pricingSchedule: pricingSchedule ?? this.pricingSchedule,
      bookings: bookings ?? this.bookings,
      patients: patients ?? this.patients,
      inquiries: inquiries ?? this.inquiries,
      chats: chats ?? this.chats,
      reviews: reviews ?? this.reviews,
    );
  }
}

class DoctorPortalCubit extends Cubit<DoctorPortalState> {
  DoctorPortalCubit() : super(_buildInitialState());

  static DoctorPortalState _buildInitialState() {
    final now = DateTime.now();

    final patients = <String, PatientProfileSummary>{
      'p1': PatientProfileSummary(
        id: 'p1',
        name: 'مريم أحمد',
        age: 27,
        gender: 'أنثى',
        avatar: 'assets/images/chat3.png',
        lupusType: 'الذئبة الحمامية المجموعية (SLE)',
        diagnosisDate: '2023/04/12',
        allergies: 'حساسية من البنسلين والسلفا',
        recentSymptoms: const [
          'إرهاق متوسط آخر 3 أيام',
          'ألم خفيف في مفاصل اليدين صباحاً',
          'طفح خفيف بعد التعرض للشمس',
        ],
        attachedReports: const [
          'تحليل ANA & Anti-dsDNA (أكتوبر 2026)',
          'صورة دم كاملة CBC (نوفمبر 2026)',
          'وظائف كلى وبول (نوفمبر 2026)',
        ],
        medications: [
          PrescribedMedItem(
            id: 'pm1',
            name: 'بلاكونيل (Plaquenil)',
            dosage: '200 mg',
            quantityCount: 1,
            quantityUnit: 'قرص',
            frequency: MedicationFrequency.daily,
            mealTiming: 'بعد العشاء',
            time: const TimeOfDay(hour: 21, minute: 0),
            notes: 'الالتزام بالجرعة يومياً مع فحص قاع عين سنوي',
            prescribedBy: 'د. أحمد المنصوري',
            prescribedAt: now.subtract(const Duration(days: 30)),
          ),
          PrescribedMedItem(
            id: 'pm2',
            name: 'بريدنيزون (Prednisone)',
            dosage: '5 mg',
            quantityCount: 1,
            quantityUnit: 'قرص',
            frequency: MedicationFrequency.daily,
            mealTiming: 'بعد الفطار',
            time: const TimeOfDay(hour: 9, minute: 0),
            notes: 'لا يتم إيقافه فجأة دون استشارة الطبيب',
            prescribedBy: 'د. أحمد المنصوري',
            prescribedAt: now.subtract(const Duration(days: 14)),
          ),
        ],
      ),
      'p2': PatientProfileSummary(
        id: 'p2',
        name: 'سارة محمود',
        age: 32,
        gender: 'أنثى',
        avatar: 'assets/images/chat2.png',
        lupusType: 'الذئبة الحمامية الجلدية',
        diagnosisDate: '2024/08/20',
        allergies: 'لا يوجد',
        recentSymptoms: const [
          'احمرار بالوجه والوجنتين',
          'حساسية شديدة للضوء',
        ],
        attachedReports: const [
          'تحليل ESR & CRP (نوفمبر 2026)',
        ],
        medications: [
          PrescribedMedItem(
            id: 'pm3',
            name: 'هيدروكسي كلوروكين',
            dosage: '200 mg',
            quantityCount: 1,
            quantityUnit: 'قرص',
            frequency: MedicationFrequency.daily,
            mealTiming: 'بعد الغداء',
            time: const TimeOfDay(hour: 15, minute: 0),
            prescribedBy: 'د. أحمد المنصوري',
            prescribedAt: now.subtract(const Duration(days: 45)),
          ),
        ],
      ),
      'p3': PatientProfileSummary(
        id: 'p3',
        name: 'أمل محمد',
        age: 24,
        gender: 'أنثى',
        avatar: 'assets/images/chat1.png',
        lupusType: 'الذئبة الحمامية المجموعية (SLE)',
        diagnosisDate: '2025/01/10',
        allergies: 'حساسية من الأسبرين',
        recentSymptoms: const [
          'صداع متكرر',
          'تعب بعد المجهود البسيط',
        ],
        attachedReports: const [
          'تحليل فيتامين د والكالسيوم (نوفمبر 2026)',
        ],
        medications: const [],
      ),
    };

    final bookings = <DoctorBookingItem>[
      const DoctorBookingItem(
        id: 'b1',
        patientId: 'p1',
        patientName: 'مريم أحمد',
        patientAvatar: 'assets/images/chat3.png',
        mode: ConsultationMode.onlineVideo,
        dateLabel: 'اليوم',
        timeLabel: '6:30 م',
        priceEgp: 300,
        patientNote: 'مراجعة نتائج تحاليل وظائف الكلى وتعديل جرعة الكورتيزون.',
        status: BookingStatus.pending,
        isToday: true,
      ),
      const DoctorBookingItem(
        id: 'b2',
        patientId: 'p2',
        patientName: 'سارة محمود',
        patientAvatar: 'assets/images/chat2.png',
        mode: ConsultationMode.clinic,
        dateLabel: 'اليوم',
        timeLabel: '8:00 م',
        priceEgp: 450,
        patientNote: 'متابعة دورية وطفح جلدي جديد بعد التعرض للشمس.',
        status: BookingStatus.confirmed,
        isToday: true,
      ),
      const DoctorBookingItem(
        id: 'b3',
        patientId: 'p3',
        patientName: 'أمل محمد',
        patientAvatar: 'assets/images/chat1.png',
        mode: ConsultationMode.freeConsultation,
        dateLabel: 'غداً',
        timeLabel: '5:30 م',
        priceEgp: 0,
        patientNote: 'استشارة مجانية أولى لفهم التشخيص وخطوات المتابعة.',
        status: BookingStatus.pending,
        isToday: false,
      ),
      const DoctorBookingItem(
        id: 'b4',
        patientId: 'p1',
        patientName: 'مريم أحمد',
        patientAvatar: 'assets/images/chat3.png',
        mode: ConsultationMode.clinic,
        dateLabel: 'الأسبوع الماضي',
        timeLabel: '7:00 م',
        priceEgp: 450,
        patientNote: 'كشف متابعة شهرية.',
        status: BookingStatus.completed,
        isToday: false,
      ),
    ];

    final inquiries = <PatientInquiryItem>[
      const PatientInquiryItem(
        id: 'inq1',
        patientId: 'p1',
        patientName: 'مريم أحمد',
        patientAvatar: 'assets/images/chat3.png',
        lupusType: 'الذئبة الحمامية المجموعية (SLE)',
        question:
            'يا دكتور هل ينفع آخد مسكن إيبوبروفين للصداع مع جرعة البريدنيزون الحالية؟ ولا فيه بديل أأمن للكلى؟',
        createdAtLabel: 'منذ 20 دقيقة',
      ),
      const PatientInquiryItem(
        id: 'inq2',
        patientId: 'p3',
        patientName: 'أمل محمد',
        patientAvatar: 'assets/images/chat1.png',
        lupusType: 'الذئبة الحمامية المجموعية (SLE)',
        question:
            'نسيت جرعة البلاكونيل إمبارح بالليل، هل أضاعف الجرعة النهاردة ولا آخد جرعة واحدة بس؟',
        createdAtLabel: 'منذ ساعتين',
      ),
      const PatientInquiryItem(
        id: 'inq3',
        patientId: 'p2',
        patientName: 'سارة محمود',
        patientAvatar: 'assets/images/chat2.png',
        lupusType: 'الذئبة الحمامية الجلدية',
        question: 'هل واقي الشمس SPF 50 كافي لو هخرج نص ساعة الصبح؟',
        createdAtLabel: 'أمس',
        doctorReply:
            'نعم، واقي شمس SPF 50+ واسع الطيف ممتاز، ويُفضّل تجديده كل ساعتين وتجنب الشمس المباشرة من 11 صباحاً حتى 3 عصراً.',
      ),
    ];

    final chats = <String, List<DoctorChatMessage>>{
      'p1': [
        DoctorChatMessage(
          id: 'c1',
          text: 'مساء الخير يا دكتور، أرفقت آخر تحاليل في البروفايل قبل معادنا النهاردة.',
          isFromDoctor: false,
          timestamp: now.subtract(const Duration(minutes: 45)),
        ),
        DoctorChatMessage(
          id: 'c2',
          text: 'أهلاً يا مريم، اطّلعت على التحاليل والحمد لله مستقرة، هنراجع الجرعة سوا في الجلسة.',
          isFromDoctor: true,
          timestamp: now.subtract(const Duration(minutes: 30)),
        ),
      ],
      'p2': [
        DoctorChatMessage(
          id: 'c3',
          text: 'مساء الخير يا دكتور، هل أحتاج أصوم قبل كشف العيادة النهاردة؟',
          isFromDoctor: false,
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
      ],
    };

    const reviews = <DoctorReviewItem>[
      DoctorReviewItem(
        id: 'r1',
        patientName: 'مريم أحمد',
        rating: 5.0,
        comment: 'دكتور متعاون جداً وبيسمع للمريض بصبر وبيتابع الجرعات بدقة.',
        dateLabel: 'منذ 3 أيام',
      ),
      DoctorReviewItem(
        id: 'r2',
        patientName: 'سارة محمود',
        rating: 4.8,
        comment: 'الاستشارة الأونلاين كانت منظمة ومريحة جداً، شكراً لحضرتك.',
        dateLabel: 'منذ أسبوع',
      ),
      DoctorReviewItem(
        id: 'r3',
        patientName: 'أمل محمد',
        rating: 5.0,
        comment: 'ممتنة جداً لمبادرة الاستشارة المجانية، فرقت معايا نفسياً.',
        dateLabel: 'منذ أسبوعين',
      ),
    ];

    return DoctorPortalState(
      isAvailable: true,
      profile: const DoctorProfileInfo(),
      pricingSchedule: const DoctorPricingSchedule(),
      bookings: bookings,
      patients: patients,
      inquiries: inquiries,
      chats: chats,
      reviews: reviews,
    );
  }

  void toggleAvailability(bool value) {
    emit(state.copyWith(isAvailable: value));
  }

  void toggleFreeConsultation(bool value) {
    emit(
      state.copyWith(
        pricingSchedule:
            state.pricingSchedule.copyWith(offersFreeConsultation: value),
      ),
    );
  }

  void updateWeeklyFreeLimit(int limit) {
    emit(
      state.copyWith(
        pricingSchedule:
            state.pricingSchedule.copyWith(weeklyFreeLimit: limit.clamp(1, 20)),
      ),
    );
  }

  void updatePricingSchedule(DoctorPricingSchedule updated) {
    emit(state.copyWith(pricingSchedule: updated));
  }

  void updateProfile(DoctorProfileInfo updated) {
    emit(state.copyWith(profile: updated));
  }

  void updateBookingStatus(String bookingId, BookingStatus status) {
    final updated = state.bookings.map((b) {
      if (b.id == bookingId) return b.copyWith(status: status);
      return b;
    }).toList();
    emit(state.copyWith(bookings: updated));
  }

  void replyToInquiry({
    required String inquiryId,
    required String reply,
    bool suggestBooking = false,
  }) {
    final updated = state.inquiries.map((inq) {
      if (inq.id == inquiryId) {
        return inq.copyWith(
          doctorReply: reply.trim(),
          suggestedBooking: suggestBooking,
        );
      }
      return inq;
    }).toList();
    emit(state.copyWith(inquiries: updated));
  }

  void sendChatMessage(String patientId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final current = List<DoctorChatMessage>.from(state.chats[patientId] ?? []);
    current.add(
      DoctorChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: trimmed,
        isFromDoctor: true,
        timestamp: DateTime.now(),
      ),
    );
    final updatedChats = Map<String, List<DoctorChatMessage>>.from(state.chats);
    updatedChats[patientId] = current;
    emit(state.copyWith(chats: updatedChats));
  }

  /// Prescribes a medication to the patient's profile AND syncs it directly to
  /// [MedicationViewModel.instance] so it appears immediately in the patient's
  /// "أدويتي" screen with reminders.
  Future<void> prescribeMedication({
    required String patientId,
    required String name,
    required String dosage,
    required double quantityCount,
    required String quantityUnit,
    required MedicationFrequency frequency,
    required String mealTiming,
    required TimeOfDay time,
    String? notes,
  }) async {
    final now = DateTime.now();
    final rxItem = PrescribedMedItem(
      id: now.millisecondsSinceEpoch.toString(),
      name: name.trim(),
      dosage: dosage.trim(),
      quantityCount: quantityCount,
      quantityUnit: quantityUnit,
      frequency: frequency,
      mealTiming: mealTiming,
      time: time,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      prescribedBy: state.profile.name,
      prescribedAt: now,
    );

    final updatedPatients =
        Map<String, PatientProfileSummary>.from(state.patients);
    final patient = updatedPatients[patientId];
    if (patient != null) {
      updatedPatients[patientId] = patient.copyWith(
        medications: [rxItem, ...patient.medications],
      );
      emit(state.copyWith(patients: updatedPatients));
    }

    // Sync directly with Patient's "أدويتي" (MedicationViewModel)
    try {
      await MedicationViewModel.instance.loadFromStorage();
      final doctorNote = [
        'موصوف بواسطة ${state.profile.name}',
        if (notes != null && notes.trim().isNotEmpty) notes.trim(),
      ].join(' • ');

      await MedicationViewModel.instance.addMedication(
        name: name.trim(),
        phases: [
          MedicationDosePhase(
            id: 'rx_${now.millisecondsSinceEpoch}',
            startDate: normalizeDate(now),
            dosage: dosage.trim(),
            quantityCount: quantityCount,
            quantityUnit: quantityUnit,
            frequency: frequency,
            doseTimes: [time],
            mealTiming: mealTiming,
          ),
        ],
        notes: doctorNote,
      );
    } catch (e) {
      debugPrint('Failed to sync prescribed medication to MedicationViewModel: $e');
    }
  }
}
