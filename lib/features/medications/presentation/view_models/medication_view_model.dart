import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/services/local_notification_service.dart';
import 'package:lupus_app/core/services/local_storage_service.dart';
import 'package:lupus_app/features/medications/data/constants/lupus_encouragement_messages.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:uuid/uuid.dart';

enum MedicationRangeMode {
  week,
  month,
}

enum MedicationDaySummaryStatus {
  none,
  allTaken,
  partial,
  missed,
  overdue,
  upcoming,
}

class MedicationAdherenceStats {
  final int takenCount;
  final int missedCount;
  final int overdueCount;
  final int totalDueSoFar;

  const MedicationAdherenceStats({
    required this.takenCount,
    required this.missedCount,
    required this.overdueCount,
    required this.totalDueSoFar,
  });

  double get adherenceRate {
    if (totalDueSoFar == 0) return 0;
    return (takenCount / totalDueSoFar).clamp(0.0, 1.0);
  }

  int get adherencePercentage => (adherenceRate * 100).round();
}

class MedicationViewModel extends ChangeNotifier {
  MedicationViewModel._();

  static final MedicationViewModel instance = MedicationViewModel._();

  final Uuid _uuid = const Uuid();
  final List<MedicationModel> _medications = [];
  final Map<String, DoseLogEntry> _doseLogs = {};

  DateTime _selectedDate = normalizeDate(DateTime.now());
  MedicationRangeMode _rangeMode = MedicationRangeMode.week;
  int _encouragementCounter = 0;
  bool _isLoaded = false;

  Future<void> loadFromStorage() async {
    if (_isLoaded) return;
    _isLoaded = true;

    try {
      final storage = LocalStorageService.instance;
      final medsJson = storage.getMedicationsJson();
      if (medsJson != null && medsJson.isNotEmpty) {
        final decoded = jsonDecode(medsJson) as List<dynamic>;
        _medications
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(MedicationModel.fromJson)
                .where((m) => m.phases.isNotEmpty),
          );
      }

      final logsJson = storage.getDoseLogsJson();
      if (logsJson != null && logsJson.isNotEmpty) {
        final decoded = jsonDecode(logsJson) as List<dynamic>;
        _doseLogs.clear();
        for (final item in decoded.whereType<Map<String, dynamic>>()) {
          final entry = DoseLogEntry.fromJson(item);
          _doseLogs[entry.key] = entry;
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load medications from SharedPreferences: $e');
    }
  }

  Future<void> _persistToStorage() async {
    try {
      final storage = LocalStorageService.instance;
      final medsJson = jsonEncode(_medications.map((m) => m.toJson()).toList());
      final logsJson =
          jsonEncode(_doseLogs.values.map((e) => e.toJson()).toList());
      await storage.saveMedicationsJson(medsJson);
      await storage.saveDoseLogsJson(logsJson);
    } catch (e) {
      debugPrint('Failed to save medications to SharedPreferences: $e');
    }
  }

  List<MedicationModel> get medications => List.unmodifiable(_medications);
  bool get isEmpty => _medications.isEmpty;
  DateTime get selectedDate => _selectedDate;
  MedicationRangeMode get rangeMode => _rangeMode;

  void selectDate(DateTime date) {
    final normalized = normalizeDate(date);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  void setRangeMode(MedicationRangeMode mode) {
    if (_rangeMode == mode) return;
    _rangeMode = mode;
    notifyListeners();
  }

  MedicationModel? getById(String id) {
    for (final med in _medications) {
      if (med.id == id) return med;
    }
    return null;
  }

  bool isDoseTaken(String medicationId, DateTime date, int timeIndex) {
    return _doseLogs.containsKey(buildDoseKey(medicationId, date, timeIndex));
  }

  DoseLogEntry? getDoseLog(String medicationId, DateTime date, int timeIndex) {
    return _doseLogs[buildDoseKey(medicationId, date, timeIndex)];
  }

  Future<MedicationModel> addMedication({
    required String name,
    String? scientificName,
    required List<MedicationDosePhase> phases,
    int reminderBeforeMinutes = 15,
    int repeatReminderEveryMinutes = 15,
    String? notes,
  }) async {
    final sortedPhases = List<MedicationDosePhase>.from(phases)
      ..sort((a, b) => a.normalizedStart.compareTo(b.normalizedStart));

    final medication = MedicationModel(
      id: _uuid.v4(),
      name: name.trim(),
      scientificName:
          scientificName?.trim().isEmpty == true ? null : scientificName?.trim(),
      phases: sortedPhases,
      reminderBeforeMinutes: reminderBeforeMinutes,
      repeatReminderEveryMinutes: repeatReminderEveryMinutes,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      createdAt: DateTime.now(),
    );

    _medications.insert(0, medication);
    notifyListeners();
    await _persistToStorage();

    await LocalNotificationService.instance.scheduleMedicationReminders(
      medication,
      isAlreadyTaken: (date, timeIndex) =>
          isDoseTaken(medication.id, date, timeIndex),
    );

    return medication;
  }

  Future<void> updateMedication(MedicationModel updated) async {
    final index = _medications.indexWhere((m) => m.id == updated.id);
    if (index == -1) return;

    final previous = _medications[index];
    await LocalNotificationService.instance
        .cancelAllMedicationReminders(previous);

    final sortedPhases = List<MedicationDosePhase>.from(updated.phases)
      ..sort((a, b) => a.normalizedStart.compareTo(b.normalizedStart));

    final normalizedUpdated = updated.copyWith(phases: sortedPhases);
    _medications[index] = normalizedUpdated;
    notifyListeners();
    await _persistToStorage();

    await LocalNotificationService.instance.scheduleMedicationReminders(
      normalizedUpdated,
      isAlreadyTaken: (date, timeIndex) =>
          isDoseTaken(normalizedUpdated.id, date, timeIndex),
    );
  }

  Future<void> deleteMedication(String id) async {
    final existing = getById(id);
    if (existing != null) {
      await LocalNotificationService.instance
          .cancelAllMedicationReminders(existing);
    }
    _medications.removeWhere((m) => m.id == id);
    _doseLogs.removeWhere((_, entry) => entry.medicationId == id);
    notifyListeners();
    await _persistToStorage();
  }

  /// Marks a dose as taken, cancels all remaining follow-up reminders for that
  /// dose on [date], and returns an encouraging lupus message.
  Future<LupusEncouragementMessage> markDoseTaken({
    required String medicationId,
    required DateTime date,
    required int timeIndex,
  }) async {
    final normalizedDay = normalizeDate(date);
    final key = buildDoseKey(medicationId, normalizedDay, timeIndex);
    _doseLogs[key] = DoseLogEntry(
      medicationId: medicationId,
      date: normalizedDay,
      timeIndex: timeIndex,
      takenAt: DateTime.now(),
    );

    await LocalNotificationService.instance.cancelMedicationDoseRemindersForDay(
      medicationId: medicationId,
      date: normalizedDay,
      timeIndex: timeIndex,
    );

    final encouragement =
        LupusEncouragementMessages.pickForIndex(_encouragementCounter++);
    notifyListeners();
    await _persistToStorage();
    return encouragement;
  }

  Future<void> unmarkDoseTaken({
    required String medicationId,
    required DateTime date,
    required int timeIndex,
  }) async {
    final normalizedDay = normalizeDate(date);
    final key = buildDoseKey(medicationId, normalizedDay, timeIndex);
    _doseLogs.remove(key);
    notifyListeners();
    await _persistToStorage();

    final med = getById(medicationId);
    if (med != null) {
      await LocalNotificationService.instance.scheduleMedicationReminders(
        med,
        isAlreadyTaken: (d, idx) => isDoseTaken(med.id, d, idx),
      );
    }
  }

  DoseStatus _computeDoseStatus({
    required String medicationId,
    required DateTime day,
    required TimeOfDay time,
    required int timeIndex,
    required DateTime now,
  }) {
    final log = getDoseLog(medicationId, day, timeIndex);
    if (log != null) return DoseStatus.taken;

    final today = normalizeDate(now);
    final normalizedDay = normalizeDate(day);

    if (normalizedDay.isBefore(today)) {
      return DoseStatus.missed;
    }

    if (normalizedDay == today) {
      final scheduled = DateTime(
        normalizedDay.year,
        normalizedDay.month,
        normalizedDay.day,
        time.hour,
        time.minute,
      );
      if (scheduled.isBefore(now)) {
        return DoseStatus.overdue;
      }
    }

    return DoseStatus.upcoming;
  }

  List<ScheduledDoseItem> dosesForDate(DateTime date) {
    final day = normalizeDate(date);
    final now = DateTime.now();
    final items = <ScheduledDoseItem>[];

    for (final med in _medications) {
      final phase = med.phaseForDate(day);
      if (phase == null || !phase.isScheduledOn(day)) continue;

      for (int i = 0; i < phase.doseTimes.length; i++) {
        final time = phase.doseTimes[i];
        final log = getDoseLog(med.id, day, i);
        final status = _computeDoseStatus(
          medicationId: med.id,
          day: day,
          time: time,
          timeIndex: i,
          now: now,
        );
        items.add(
          ScheduledDoseItem(
            medication: med,
            phase: phase,
            date: day,
            time: time,
            timeIndex: i,
            status: status,
            takenAt: log?.takenAt,
          ),
        );
      }
    }

    items.sort((a, b) {
      final aMinutes = a.time.hour * 60 + a.time.minute;
      final bMinutes = b.time.hour * 60 + b.time.minute;
      return aMinutes.compareTo(bMinutes);
    });

    return items;
  }

  List<ScheduledDoseItem> dosesForMedicationOnDate(
    String medicationId,
    DateTime date,
  ) {
    final med = getById(medicationId);
    if (med == null) return const [];

    final day = normalizeDate(date);
    final phase = med.phaseForDate(day);
    if (phase == null || !phase.isScheduledOn(day)) return const [];

    final now = DateTime.now();
    return List.generate(phase.doseTimes.length, (i) {
      final time = phase.doseTimes[i];
      final log = getDoseLog(med.id, day, i);
      final status = _computeDoseStatus(
        medicationId: med.id,
        day: day,
        time: time,
        timeIndex: i,
        now: now,
      );
      return ScheduledDoseItem(
        medication: med,
        phase: phase,
        date: day,
        time: time,
        timeIndex: i,
        status: status,
        takenAt: log?.takenAt,
      );
    });
  }

  List<ScheduledDoseItem> get todayActiveReminders {
    final todayDoses = dosesForDate(DateTime.now());
    return todayDoses.where((d) => !d.isTaken).toList();
  }

  List<ScheduledDoseItem> get overdueDosesToday {
    final todayDoses = dosesForDate(DateTime.now());
    return todayDoses.where((d) => d.isOverdue).toList();
  }

  /// Days of the current week starting from Saturday (matching Arabic UI: س ح ن ث ر خ ج)
  List<DateTime> get currentWeekDays {
    final anchor = _selectedDate;
    // Saturday is weekday 6 in Dart (Mon=1 .. Sat=6, Sun=7)
    final daysSinceSaturday = (anchor.weekday % 7 + 1) % 7;
    final saturday = anchor.subtract(Duration(days: daysSinceSaturday));
    return List.generate(7, (i) => saturday.add(Duration(days: i)));
  }

  /// Days of the selected month
  List<DateTime> get currentMonthDays {
    final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final daysInMonth =
        DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    return List.generate(
      daysInMonth,
      (i) => DateTime(firstDay.year, firstDay.month, i + 1),
    );
  }

  MedicationDaySummaryStatus summaryForDay(DateTime day) {
    final doses = dosesForDate(day);
    if (doses.isEmpty) return MedicationDaySummaryStatus.none;

    final taken = doses.where((d) => d.isTaken).length;
    if (taken == doses.length) return MedicationDaySummaryStatus.allTaken;
    if (taken > 0) return MedicationDaySummaryStatus.partial;
    if (doses.any((d) => d.isOverdue)) {
      return MedicationDaySummaryStatus.overdue;
    }
    if (doses.any((d) => d.isMissed)) {
      return MedicationDaySummaryStatus.missed;
    }
    return MedicationDaySummaryStatus.upcoming;
  }

  MedicationDaySummaryStatus summaryForMedicationOnDay(
    String medicationId,
    DateTime day,
  ) {
    final doses = dosesForMedicationOnDate(medicationId, day);
    if (doses.isEmpty) return MedicationDaySummaryStatus.none;

    final taken = doses.where((d) => d.isTaken).length;
    if (taken == doses.length) return MedicationDaySummaryStatus.allTaken;
    if (taken > 0) return MedicationDaySummaryStatus.partial;
    if (doses.any((d) => d.isOverdue)) {
      return MedicationDaySummaryStatus.overdue;
    }
    if (doses.any((d) => d.isMissed)) {
      return MedicationDaySummaryStatus.missed;
    }
    return MedicationDaySummaryStatus.upcoming;
  }

  /// Adherence percentage for the header card ("رحلتي مع العلاج")
  double get currentRangeProgress {
    final days = _rangeMode == MedicationRangeMode.week
        ? currentWeekDays
        : currentMonthDays;
    final today = normalizeDate(DateTime.now());
    int total = 0;
    int taken = 0;

    for (final day in days) {
      if (day.isAfter(today)) continue;
      final doses = dosesForDate(day);
      total += doses.length;
      taken += doses.where((d) => d.isTaken).length;
    }

    if (total == 0) return 0;
    return (taken / total).clamp(0.0, 1.0);
  }

  int get currentRangePercentage => (currentRangeProgress * 100).round();

  MedicationAdherenceStats adherenceStatsForMedication(String medicationId) {
    final med = getById(medicationId);
    if (med == null) {
      return const MedicationAdherenceStats(
        takenCount: 0,
        missedCount: 0,
        overdueCount: 0,
        totalDueSoFar: 0,
      );
    }

    final today = normalizeDate(DateTime.now());
    final start = med.startDate;
    if (today.isBefore(start)) {
      return const MedicationAdherenceStats(
        takenCount: 0,
        missedCount: 0,
        overdueCount: 0,
        totalDueSoFar: 0,
      );
    }

    final end = med.endDate != null && med.endDate!.isBefore(today)
        ? med.endDate!
        : today;

    int taken = 0;
    int missed = 0;
    int overdue = 0;
    int totalDue = 0;

    DateTime cursor = start;
    while (!cursor.isAfter(end)) {
      final doses = dosesForMedicationOnDate(medicationId, cursor);
      for (final d in doses) {
        if (d.status == DoseStatus.taken) {
          taken++;
          totalDue++;
        } else if (d.status == DoseStatus.missed) {
          missed++;
          totalDue++;
        } else if (d.status == DoseStatus.overdue) {
          overdue++;
          totalDue++;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    return MedicationAdherenceStats(
      takenCount: taken,
      missedCount: missed,
      overdueCount: overdue,
      totalDueSoFar: totalDue,
    );
  }
}
