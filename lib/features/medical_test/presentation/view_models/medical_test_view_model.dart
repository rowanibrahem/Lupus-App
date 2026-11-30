import 'package:flutter/material.dart';
import 'package:lupus_app/core/services/local_notification_service.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:lupus_app/features/medical_test/data/services/medical_file_service.dart';
import 'package:uuid/uuid.dart';

enum MedicalTestFilter {
  all,
  scheduled,
  old,
}

class MedicalTestViewModel extends ChangeNotifier {
  MedicalTestViewModel._();

  static final MedicalTestViewModel instance = MedicalTestViewModel._();

  final MedicalFileService fileService = MedicalFileService();
  final Uuid _uuid = const Uuid();

  final List<MedicalTestModel> _tests = [];
  MedicalTestFilter _selectedFilter = MedicalTestFilter.all;

  List<MedicalTestModel> get allTests => List.unmodifiable(_tests);
  MedicalTestFilter get selectedFilter => _selectedFilter;

  List<MedicalTestModel> get filteredTests {
    switch (_selectedFilter) {
      case MedicalTestFilter.all:
        return List.unmodifiable(_tests);
      case MedicalTestFilter.scheduled:
        return List.unmodifiable(
          _tests.where((t) => t.isScheduledTest),
        );
      case MedicalTestFilter.old:
        return List.unmodifiable(
          _tests.where((t) => t.isOldTest),
        );
    }
  }

  List<MedicalTestModel> get upcomingReminders => List.unmodifiable(
        _tests.where(
          (t) =>
              t.isScheduledTest &&
              !t.isCompleted &&
              !t.hasResults &&
              t.reminderBefore != null &&
              t.reminderBefore != 'بدون تنبيه',
        ),
      );

  bool get isEmpty => _tests.isEmpty;

  void setFilter(MedicalTestFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  MedicalTestModel? getById(String id) {
    for (final test in _tests) {
      if (test.id == id) return test;
    }
    return null;
  }

  void addOldTest({
    required String testName,
    String? doctorName,
    required DateTime date,
    String? notes,
    List<MedicalTestFile> files = const [],
  }) {
    final test = MedicalTestModel(
      id: _uuid.v4(),
      type: MedicalTestType.oldTest,
      testName: testName.trim(),
      doctorName: doctorName?.trim().isEmpty == true ? null : doctorName?.trim(),
      date: date,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      files: List.of(files),
      createdAt: DateTime.now(),
    );
    _tests.insert(0, test);
    notifyListeners();
  }

  Future<bool> addScheduledTest({
    required String testName,
    required DateTime date,
    required TimeOfDay time,
    String? recurrence,
    String? location,
    String? reminderBefore,
  }) async {
    final test = MedicalTestModel(
      id: _uuid.v4(),
      type: MedicalTestType.scheduledTest,
      testName: testName.trim(),
      date: date,
      time: time,
      recurrence: recurrence,
      location: location?.trim().isEmpty == true ? null : location?.trim(),
      reminderBefore: reminderBefore,
      createdAt: DateTime.now(),
    );
    _tests.insert(0, test);
    notifyListeners();
    return LocalNotificationService.instance.scheduleMedicalTestReminder(test);
  }

  Future<bool> rescheduleTest({
    required String testId,
    required DateTime newDate,
    required TimeOfDay newTime,
    String? newReminderBefore,
  }) async {
    final index = _tests.indexWhere((t) => t.id == testId);
    if (index == -1) return false;

    final existing = _tests[index];
    final updated = existing.copyWith(
      date: newDate,
      time: newTime,
      reminderBefore: newReminderBefore ?? existing.reminderBefore,
      isCompleted: false,
    );
    _tests[index] = updated;
    notifyListeners();

    await LocalNotificationService.instance.cancelMedicalTestReminder(testId);
    return LocalNotificationService.instance
        .scheduleMedicalTestReminder(updated);
  }

  void markTestCompleted(String testId) {
    final index = _tests.indexWhere((t) => t.id == testId);
    if (index == -1) return;

    final existing = _tests[index];
    _tests[index] = existing.copyWith(isCompleted: true);
    LocalNotificationService.instance.cancelMedicalTestReminder(testId);
    notifyListeners();
  }

  void deleteTest(String id) {
    _tests.removeWhere((test) => test.id == id);
    LocalNotificationService.instance.cancelMedicalTestReminder(id);
    notifyListeners();
  }

  void addFilesToTest(String testId, List<MedicalTestFile> newFiles) {
    if (newFiles.isEmpty) return;
    final index = _tests.indexWhere((t) => t.id == testId);
    if (index == -1) return;

    final existing = _tests[index];
    _tests[index] = existing.copyWith(
      files: [...existing.files, ...newFiles],
      isCompleted: existing.isScheduledTest ? true : existing.isCompleted,
    );
    if (existing.isScheduledTest) {
      LocalNotificationService.instance.cancelMedicalTestReminder(testId);
    }
    notifyListeners();
  }

  void removeFileFromTest(String testId, String fileId) {
    final index = _tests.indexWhere((t) => t.id == testId);
    if (index == -1) return;

    final existing = _tests[index];
    _tests[index] = existing.copyWith(
      files: existing.files.where((f) => f.id != fileId).toList(),
    );
    notifyListeners();
  }

  void updateTestNotes(String testId, String? notes) {
    final index = _tests.indexWhere((t) => t.id == testId);
    if (index == -1) return;

    final existing = _tests[index];
    final cleaned = notes?.trim();
    _tests[index] = existing.copyWith(
      notes: (cleaned == null || cleaned.isEmpty) ? null : cleaned,
    );
    notifyListeners();
  }
}
