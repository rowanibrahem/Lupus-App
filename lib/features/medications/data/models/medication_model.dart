import 'package:flutter/material.dart';

enum MedicationFrequency {
  daily,
  everyOtherDay,
  weekly,
  asNeeded,
}

extension MedicationFrequencyX on MedicationFrequency {
  String get label {
    switch (this) {
      case MedicationFrequency.daily:
        return 'يوميًا';
      case MedicationFrequency.everyOtherDay:
        return 'يوم بعد يوم';
      case MedicationFrequency.weekly:
        return 'أسبوعيًا';
      case MedicationFrequency.asNeeded:
        return 'عند اللزوم';
    }
  }
}

enum DoseStatus {
  taken,
  overdue,
  missed,
  upcoming,
}

extension DoseStatusX on DoseStatus {
  String get label {
    switch (this) {
      case DoseStatus.taken:
        return 'تم أخذ الجرعة';
      case DoseStatus.overdue:
        return 'متأخرة • جاري التذكير';
      case DoseStatus.missed:
        return 'لم يتم أخذ الجرعة';
      case DoseStatus.upcoming:
        return 'موعد قادم';
    }
  }
}

DateTime normalizeDate(DateTime date) =>
    DateTime(date.year, date.month, date.day);

String formatArabicDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '${date.year}/$month/$day';
}

String formatShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month';
}

String formatArabicTime(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'ص' : 'م';
  return '$hour:$minute $period';
}

String formatQuantityArabic(double count, String unit) {
  if (count == 0.5) {
    return 'نصف $unit';
  }
  if (count == 1) {
    return '$unit واحد';
  }
  if (count == 2) {
    if (unit == 'قرص') return 'قرصان';
    if (unit == 'كبسولة') return 'كبسولتان';
    if (unit == 'حقنة') return 'حقنتان';
    return '2 $unit';
  }
  final formatted = count == count.roundToDouble()
      ? count.toInt().toString()
      : count.toStringAsFixed(1);
  if (unit == 'قرص' && count >= 3 && count <= 10) {
    return '$formatted أقراص';
  }
  if (unit == 'كبسولة' && count >= 3 && count <= 10) {
    return '$formatted كبسولات';
  }
  return '$formatted $unit';
}

class MedicationDosePhase {
  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final String dosage; // e.g. "400 ملغ"
  final double quantityCount; // e.g. 1, 2, 0.5
  final String quantityUnit; // e.g. "قرص", "كبسولة", "مل", "حقنة"
  final MedicationFrequency frequency;
  final List<TimeOfDay> doseTimes;
  final String mealTiming; // e.g. "قبل الفطار"

  const MedicationDosePhase({
    required this.id,
    required this.startDate,
    this.endDate,
    required this.dosage,
    required this.quantityCount,
    this.quantityUnit = 'قرص',
    this.frequency = MedicationFrequency.daily,
    required this.doseTimes,
    this.mealTiming = 'بعد الفطار',
  });

  DateTime get normalizedStart => normalizeDate(startDate);
  DateTime? get normalizedEnd =>
      endDate == null ? null : normalizeDate(endDate!);

  bool containsDate(DateTime date) {
    final day = normalizeDate(date);
    if (day.isBefore(normalizedStart)) return false;
    if (normalizedEnd != null && day.isAfter(normalizedEnd!)) return false;
    return true;
  }

  bool isScheduledOn(DateTime date) {
    if (!containsDate(date)) return false;
    final day = normalizeDate(date);
    switch (frequency) {
      case MedicationFrequency.daily:
        return true;
      case MedicationFrequency.everyOtherDay:
        return day.difference(normalizedStart).inDays % 2 == 0;
      case MedicationFrequency.weekly:
        return day.weekday == normalizedStart.weekday;
      case MedicationFrequency.asNeeded:
        return true;
    }
  }

  String get formattedQuantity =>
      formatQuantityArabic(quantityCount, quantityUnit);

  String get summaryLine {
    final parts = <String>[formattedQuantity];
    if (dosage.trim().isNotEmpty) {
      parts.add(dosage.trim());
    }
    return parts.join(' ، ');
  }

  String get formattedRange {
    final start = formatArabicDate(normalizedStart);
    if (normalizedEnd == null) {
      return 'من $start • مستمر';
    }
    return 'من $start إلى ${formatArabicDate(normalizedEnd!)}';
  }

  MedicationDosePhase copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    String? dosage,
    double? quantityCount,
    String? quantityUnit,
    MedicationFrequency? frequency,
    List<TimeOfDay>? doseTimes,
    String? mealTiming,
  }) {
    return MedicationDosePhase(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      dosage: dosage ?? this.dosage,
      quantityCount: quantityCount ?? this.quantityCount,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      frequency: frequency ?? this.frequency,
      doseTimes: doseTimes ?? this.doseTimes,
      mealTiming: mealTiming ?? this.mealTiming,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startDate': normalizedStart.toIso8601String(),
        'endDate': normalizedEnd?.toIso8601String(),
        'dosage': dosage,
        'quantityCount': quantityCount,
        'quantityUnit': quantityUnit,
        'frequency': frequency.name,
        'doseTimes': doseTimes
            .map((t) => {'hour': t.hour, 'minute': t.minute})
            .toList(),
        'mealTiming': mealTiming,
      };

  factory MedicationDosePhase.fromJson(Map<String, dynamic> json) {
    final freqName = json['frequency'] as String? ?? 'daily';
    final frequency = MedicationFrequency.values.firstWhere(
      (f) => f.name == freqName,
      orElse: () => MedicationFrequency.daily,
    );

    final rawTimes = (json['doseTimes'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(
          (t) => TimeOfDay(
            hour: t['hour'] as int? ?? 9,
            minute: t['minute'] as int? ?? 0,
          ),
        )
        .toList();

    return MedicationDosePhase(
      id: json['id'] as String? ?? '',
      startDate: DateTime.tryParse(json['startDate'] as String? ?? '') ??
          normalizeDate(DateTime.now()),
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'] as String)
          : null,
      dosage: json['dosage'] as String? ?? '',
      quantityCount: (json['quantityCount'] as num?)?.toDouble() ?? 1,
      quantityUnit: json['quantityUnit'] as String? ?? 'قرص',
      frequency: frequency,
      doseTimes: rawTimes.isEmpty
          ? const [TimeOfDay(hour: 21, minute: 0)]
          : rawTimes,
      mealTiming: json['mealTiming'] as String? ?? 'قبل الفطار',
    );
  }
}

class MedicationModel {
  final String id;
  final String name;
  final String? scientificName;
  final List<MedicationDosePhase> phases;
  final int reminderBeforeMinutes;
  final int repeatReminderEveryMinutes;
  final String? notes;
  final DateTime createdAt;

  const MedicationModel({
    required this.id,
    required this.name,
    this.scientificName,
    required this.phases,
    this.reminderBeforeMinutes = 15,
    this.repeatReminderEveryMinutes = 15,
    this.notes,
    required this.createdAt,
  });

  bool get isTapered => phases.length > 1;

  DateTime get startDate {
    DateTime earliest = phases.first.normalizedStart;
    for (final phase in phases.skip(1)) {
      if (phase.normalizedStart.isBefore(earliest)) {
        earliest = phase.normalizedStart;
      }
    }
    return earliest;
  }

  DateTime? get endDate {
    DateTime? latest;
    for (final phase in phases) {
      if (phase.normalizedEnd == null) return null;
      if (latest == null || phase.normalizedEnd!.isAfter(latest)) {
        latest = phase.normalizedEnd;
      }
    }
    return latest;
  }

  MedicationDosePhase? phaseForDate(DateTime date) {
    final day = normalizeDate(date);
    for (final phase in phases) {
      if (phase.containsDate(day)) return phase;
    }
    return null;
  }

  MedicationDosePhase get currentOrLatestPhase {
    final today = normalizeDate(DateTime.now());
    final active = phaseForDate(today);
    if (active != null) return active;
    if (today.isBefore(startDate)) return phases.first;
    return phases.last;
  }

  bool isScheduledOn(DateTime date) {
    final phase = phaseForDate(date);
    if (phase == null) return false;
    return phase.isScheduledOn(date);
  }

  bool isCompletedAsOf(DateTime date) {
    final end = endDate;
    if (end == null) return false;
    return normalizeDate(date).isAfter(end);
  }

  int? get totalTreatmentDays {
    final end = endDate;
    if (end == null) return null;
    return end.difference(startDate).inDays + 1;
  }

  int elapsedDaysAsOf(DateTime date) {
    final day = normalizeDate(date);
    if (day.isBefore(startDate)) return 0;
    final end = endDate;
    if (end != null && day.isAfter(end)) {
      return end.difference(startDate).inDays + 1;
    }
    return day.difference(startDate).inDays + 1;
  }

  MedicationModel copyWith({
    String? id,
    String? name,
    String? scientificName,
    List<MedicationDosePhase>? phases,
    int? reminderBeforeMinutes,
    int? repeatReminderEveryMinutes,
    String? notes,
    DateTime? createdAt,
  }) {
    return MedicationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      scientificName: scientificName ?? this.scientificName,
      phases: phases ?? this.phases,
      reminderBeforeMinutes:
          reminderBeforeMinutes ?? this.reminderBeforeMinutes,
      repeatReminderEveryMinutes:
          repeatReminderEveryMinutes ?? this.repeatReminderEveryMinutes,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'scientificName': scientificName,
        'phases': phases.map((p) => p.toJson()).toList(),
        'reminderBeforeMinutes': reminderBeforeMinutes,
        'repeatReminderEveryMinutes': repeatReminderEveryMinutes,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MedicationModel.fromJson(Map<String, dynamic> json) {
    final parsedPhases = (json['phases'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(MedicationDosePhase.fromJson)
        .toList();

    return MedicationModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      scientificName: json['scientificName'] as String?,
      phases: parsedPhases,
      reminderBeforeMinutes: json['reminderBeforeMinutes'] as int? ?? 15,
      repeatReminderEveryMinutes:
          json['repeatReminderEveryMinutes'] as int? ?? 15,
      notes: json['notes'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class DoseLogEntry {
  final String medicationId;
  final DateTime date;
  final int timeIndex;
  final DateTime takenAt;

  const DoseLogEntry({
    required this.medicationId,
    required this.date,
    required this.timeIndex,
    required this.takenAt,
  });

  String get key => buildDoseKey(medicationId, date, timeIndex);

  Map<String, dynamic> toJson() => {
        'medicationId': medicationId,
        'date': normalizeDate(date).toIso8601String(),
        'timeIndex': timeIndex,
        'takenAt': takenAt.toIso8601String(),
      };

  factory DoseLogEntry.fromJson(Map<String, dynamic> json) {
    return DoseLogEntry(
      medicationId: json['medicationId'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ??
          normalizeDate(DateTime.now()),
      timeIndex: json['timeIndex'] as int? ?? 0,
      takenAt: DateTime.tryParse(json['takenAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

String buildDoseKey(String medicationId, DateTime date, int timeIndex) {
  final d = normalizeDate(date);
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$medicationId|${d.year}-$month-$day|$timeIndex';
}

class ScheduledDoseItem {
  final MedicationModel medication;
  final MedicationDosePhase phase;
  final DateTime date;
  final TimeOfDay time;
  final int timeIndex;
  final DoseStatus status;
  final DateTime? takenAt;

  const ScheduledDoseItem({
    required this.medication,
    required this.phase,
    required this.date,
    required this.time,
    required this.timeIndex,
    required this.status,
    this.takenAt,
  });

  String get key => buildDoseKey(medication.id, date, timeIndex);

  DateTime get scheduledDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );

  String get formattedTime => formatArabicTime(time);

  bool get isTaken => status == DoseStatus.taken;
  bool get isOverdue => status == DoseStatus.overdue;
  bool get isMissed => status == DoseStatus.missed;
}
