import 'package:flutter/material.dart';

enum MedicalTestType {
  oldTest,
  scheduledTest,
}

class MedicalTestFile {
  final String id;
  final String name;
  final String path;
  final String extension;
  final int sizeBytes;
  final DateTime uploadedAt;

  const MedicalTestFile({
    required this.id,
    required this.name,
    required this.path,
    required this.extension,
    required this.sizeBytes,
    required this.uploadedAt,
  });

  bool get isPdf => extension.toLowerCase() == 'pdf';

  bool get isImage {
    final ext = extension.toLowerCase();
    return ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp';
  }

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  MedicalTestFile copyWith({
    String? id,
    String? name,
    String? path,
    String? extension,
    int? sizeBytes,
    DateTime? uploadedAt,
  }) {
    return MedicalTestFile(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      extension: extension ?? this.extension,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'path': path,
        'extension': extension,
        'sizeBytes': sizeBytes,
        'uploadedAt': uploadedAt.toIso8601String(),
      };

  factory MedicalTestFile.fromJson(Map<String, dynamic> json) {
    return MedicalTestFile(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      extension: json['extension'] as String,
      sizeBytes: json['sizeBytes'] as int? ?? 0,
      uploadedAt: DateTime.tryParse(json['uploadedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class MedicalTestModel {
  final String id;
  final MedicalTestType type;
  final String testName;
  final String? doctorName;
  final DateTime date;
  final TimeOfDay? time;
  final String? recurrence;
  final String? location;
  final String? reminderBefore;
  final String? notes;
  final List<MedicalTestFile> files;
  final bool isCompleted;
  final DateTime createdAt;

  const MedicalTestModel({
    required this.id,
    required this.type,
    required this.testName,
    this.doctorName,
    required this.date,
    this.time,
    this.recurrence,
    this.location,
    this.reminderBefore,
    this.notes,
    this.files = const [],
    this.isCompleted = false,
    required this.createdAt,
  });

  bool get isOldTest => type == MedicalTestType.oldTest;
  bool get isScheduledTest => type == MedicalTestType.scheduledTest;
  bool get hasResults => files.isNotEmpty;

  DateTime get scheduledDateTime {
    if (time == null) {
      return DateTime(date.year, date.month, date.day, 23, 59);
    }
    return DateTime(
      date.year,
      date.month,
      date.day,
      time!.hour,
      time!.minute,
    );
  }

  bool get isDueOrPast =>
      isScheduledTest && !scheduledDateTime.isAfter(DateTime.now());

  bool get isDueAndPending => isDueOrPast && !isCompleted && !hasResults;

  String get statusLabel {
    if (isOldTest) {
      return hasResults ? 'تحليل سابق • ${files.length} ملف' : 'تحليل سابق';
    }
    if (hasResults) {
      return 'تم التحليل ورفع النتيجة';
    }
    if (isCompleted) {
      return 'تم عمل التحليل • ارفع النتيجة';
    }
    if (isDueOrPast) {
      return 'حان الموعد';
    }
    return 'موعد قادم';
  }

  String get formattedDate {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}/$month/$day';
  }

  String? get formattedTime {
    if (time == null) return null;
    final hour = time!.hourOfPeriod == 0 ? 12 : time!.hourOfPeriod;
    final minute = time!.minute.toString().padLeft(2, '0');
    final period = time!.period == DayPeriod.am ? 'ص' : 'م';
    return '$hour:$minute $period';
  }

  MedicalTestModel copyWith({
    String? id,
    MedicalTestType? type,
    String? testName,
    String? doctorName,
    DateTime? date,
    TimeOfDay? time,
    String? recurrence,
    String? location,
    String? reminderBefore,
    String? notes,
    List<MedicalTestFile>? files,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return MedicalTestModel(
      id: id ?? this.id,
      type: type ?? this.type,
      testName: testName ?? this.testName,
      doctorName: doctorName ?? this.doctorName,
      date: date ?? this.date,
      time: time ?? this.time,
      recurrence: recurrence ?? this.recurrence,
      location: location ?? this.location,
      reminderBefore: reminderBefore ?? this.reminderBefore,
      notes: notes ?? this.notes,
      files: files ?? this.files,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
