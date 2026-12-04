import 'package:flutter_bloc/flutter_bloc.dart';

class FamilySupportMessage {
  final String id;
  final String text;
  final DateTime sentAt;

  const FamilySupportMessage({
    required this.id,
    required this.text,
    required this.sentAt,
  });
}

class FamilyPortalState {
  final String caregiverName;
  final String kinship;
  final String linkedPatientName;
  final String linkedPatientCode;
  final bool isLinked;
  final bool notifyMissedDose;
  final bool notifyUpcomingTest;
  final List<FamilySupportMessage> sentMessages;

  const FamilyPortalState({
    this.caregiverName = 'أحمد علي',
    this.kinship = 'أخ',
    this.linkedPatientName = 'مريم أحمد',
    this.linkedPatientCode = 'LUPUS-2026',
    this.isLinked = true,
    this.notifyMissedDose = true,
    this.notifyUpcomingTest = true,
    this.sentMessages = const [],
  });

  FamilyPortalState copyWith({
    String? caregiverName,
    String? kinship,
    String? linkedPatientName,
    String? linkedPatientCode,
    bool? isLinked,
    bool? notifyMissedDose,
    bool? notifyUpcomingTest,
    List<FamilySupportMessage>? sentMessages,
  }) {
    return FamilyPortalState(
      caregiverName: caregiverName ?? this.caregiverName,
      kinship: kinship ?? this.kinship,
      linkedPatientName: linkedPatientName ?? this.linkedPatientName,
      linkedPatientCode: linkedPatientCode ?? this.linkedPatientCode,
      isLinked: isLinked ?? this.isLinked,
      notifyMissedDose: notifyMissedDose ?? this.notifyMissedDose,
      notifyUpcomingTest: notifyUpcomingTest ?? this.notifyUpcomingTest,
      sentMessages: sentMessages ?? this.sentMessages,
    );
  }
}

class FamilyPortalCubit extends Cubit<FamilyPortalState> {
  FamilyPortalCubit() : super(const FamilyPortalState());

  void updateCaregiverInfo({
    String? caregiverName,
    String? kinship,
  }) {
    emit(
      state.copyWith(
        caregiverName: (caregiverName != null && caregiverName.trim().isNotEmpty)
            ? caregiverName.trim()
            : state.caregiverName,
        kinship: (kinship != null && kinship.trim().isNotEmpty)
            ? kinship.trim()
            : state.kinship,
      ),
    );
  }

  void linkPatientByCode(String code, {String? patientName}) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;
    emit(
      state.copyWith(
        linkedPatientCode: trimmed.toUpperCase(),
        linkedPatientName: (patientName != null && patientName.trim().isNotEmpty)
            ? patientName.trim()
            : state.linkedPatientName,
        isLinked: true,
      ),
    );
  }

  void toggleMissedDoseAlert(bool value) {
    emit(state.copyWith(notifyMissedDose: value));
  }

  void toggleUpcomingTestAlert(bool value) {
    emit(state.copyWith(notifyUpcomingTest: value));
  }

  void sendEncouragementMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final msg = FamilySupportMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: trimmed,
      sentAt: DateTime.now(),
    );
    emit(state.copyWith(sentMessages: [msg, ...state.sentMessages]));
  }
}
