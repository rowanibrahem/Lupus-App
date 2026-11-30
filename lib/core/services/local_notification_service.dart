import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lupus_app/core/services/navigation_service.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:lupus_app/features/medications/data/models/medication_model.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  static const String _medicalTestsChannelId = 'medical_tests_reminders';
  static const String _medicalTestsChannelName = 'تنبيهات مواعيد التحاليل';
  static const String _medicalTestsChannelDesc =
      'إشعارات التذكير بمواعيد التحاليل الطبية قبل موعدها';

  static const String _medicationsChannelId = 'medications_reminders';
  static const String _medicationsChannelName = 'تنبيهات مواعيد الأدوية';
  static const String _medicationsChannelDesc =
      'إشعارات التذكير اليومي بمواعيد الجرعات والمتابعة حتى أخذ الدواء';

  static const int _maxFollowUpReminders = 6;
  static const int _scheduleHorizonDays = 7;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    tz_data.initializeTimeZones();
    _configureLocalTimeZone();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      await _requestPermissions();
      _isInitialized = true;
    } catch (e) {
      debugPrint('LocalNotificationService init error: $e');
    }
  }

  void _configureLocalTimeZone() {
    final localOffset = DateTime.now().timeZoneOffset;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == localOffset) {
        tz.setLocalLocation(location);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  Future<void> _requestPermissions() async {
    if (kIsWeb) return;

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      await androidPlugin?.requestExactAlarmsPermission();
    } else if (Platform.isIOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    if (payload.startsWith('med:')) {
      final medicationId = payload.substring(4);
      NavigationService.navigatorKey.currentState?.pushNamed(
        Routes.myMedicationDetails,
        arguments: medicationId,
      );
      return;
    }

    NavigationService.navigatorKey.currentState?.pushNamed(
      Routes.medicalTestDetails,
      arguments: payload,
    );
  }

  int _notificationIdFor(String testId) => testId.hashCode & 0x7fffffff;

  Duration? _reminderOffset(String? reminderBefore) {
    switch (reminderBefore) {
      case 'قبل الموعد بيوم':
        return const Duration(days: 1);
      case 'قبل الموعد بساعة':
        return const Duration(hours: 1);
      case 'قبل الموعد بـ 30 دقيقة':
        return const Duration(minutes: 30);
      case 'قبل الموعد بـ 15 دقيقة':
        return const Duration(minutes: 15);
      case 'في نفس الموعد':
        return Duration.zero;
      case 'بدون تنبيه':
      default:
        return null;
    }
  }

  DateTimeComponents? _recurrenceComponents(String? recurrence) {
    switch (recurrence) {
      case 'أسبوعياً':
        return DateTimeComponents.dayOfWeekAndTime;
      case 'شهرياً':
        return DateTimeComponents.dayOfMonthAndTime;
      case 'سنوياً':
        return DateTimeComponents.dateAndTime;
      default:
        return null;
    }
  }

  Future<bool> scheduleMedicalTestReminder(MedicalTestModel test) async {
    if (!test.isScheduledTest) return false;

    final offset = _reminderOffset(test.reminderBefore);
    if (offset == null) return false;

    if (!_isInitialized) {
      await init();
    }

    final now = DateTime.now();
    DateTime triggerTime = test.scheduledDateTime.subtract(offset);

    // If the reminder offset puts it in the past but the appointment itself is
    // still ahead, notify at the appointment time instead.
    if (!triggerTime.isAfter(now)) {
      if (test.scheduledDateTime.isAfter(now)) {
        triggerTime = test.scheduledDateTime;
      } else {
        return false;
      }
    }

    final tzScheduledDate = tz.TZDateTime.from(triggerTime, tz.local);

    final locationPart =
        test.location != null ? ' • المكان: ${test.location}' : '';
    final timePart = test.formattedTime != null ? ' الساعة ${test.formattedTime}' : '';
    final body =
        'لديك موعد تحليل ${test.testName}$timePart$locationPart. لا تنسَ رفع النتيجة بعد استلامها.';

    const androidDetails = AndroidNotificationDetails(
      _medicalTestsChannelId,
      _medicalTestsChannelName,
      channelDescription: _medicalTestsChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    try {
      await _plugin.zonedSchedule(
        id: _notificationIdFor(test.id),
        title: 'تذكير بموعد تحليل: ${test.testName}',
        body: body,
        scheduledDate: tzScheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: _recurrenceComponents(test.recurrence),
        payload: test.id,
      );
      return true;
    } catch (e) {
      // Fallback to inexact alarm if exact alarm permission is denied on Android 14+
      try {
        await _plugin.zonedSchedule(
          id: _notificationIdFor(test.id),
          title: 'تذكير بموعد تحليل: ${test.testName}',
          body: body,
          scheduledDate: tzScheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: _recurrenceComponents(test.recurrence),
          payload: test.id,
        );
        return true;
      } catch (fallbackError) {
        debugPrint('Failed to schedule notification: $fallbackError');
        return false;
      }
    }
  }

  Future<void> cancelMedicalTestReminder(String testId) async {
    if (!_isInitialized) return;
    try {
      await _plugin.cancel(id: _notificationIdFor(testId));
    } catch (e) {
      debugPrint('Failed to cancel notification: $e');
    }
  }

  int _medicationNotificationId({
    required String medicationId,
    required DateTime date,
    required int timeIndex,
    required int slot, // 0 = pre, 1 = on-time, 2.. = follow-up nag reminders
  }) {
    final d = normalizeDate(date);
    final raw =
        'med|$medicationId|${d.year}-${d.month}-${d.day}|$timeIndex|$slot';
    return raw.hashCode & 0x7fffffff;
  }

  NotificationDetails _medicationNotificationDetails() {
    const androidDetails = AndroidNotificationDetails(
      _medicationsChannelId,
      _medicationsChannelName,
      channelDescription: _medicationsChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  Future<void> _scheduleSingleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime triggerTime,
    required NotificationDetails details,
    required String payload,
  }) async {
    final tzDate = tz.TZDateTime.from(triggerTime, tz.local);
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      } catch (e) {
        debugPrint('Failed to schedule medication notification: $e');
      }
    }
  }

  /// Schedules pre-dose reminder, exact-time reminder, and persistent follow-up
  /// reminders (every [repeatReminderEveryMinutes] until marked taken) for the
  /// next [_scheduleHorizonDays] days.
  Future<void> scheduleMedicationReminders(
    MedicationModel medication, {
    bool Function(DateTime date, int timeIndex)? isAlreadyTaken,
  }) async {
    if (!_isInitialized) {
      await init();
    }

    final now = DateTime.now();
    final today = normalizeDate(now);
    final details = _medicationNotificationDetails();
    final payload = 'med:${medication.id}';

    for (int offset = 0; offset < _scheduleHorizonDays; offset++) {
      final day = today.add(Duration(days: offset));
      final phase = medication.phaseForDate(day);
      if (phase == null || !phase.isScheduledOn(day)) continue;
      if (phase.frequency == MedicationFrequency.asNeeded) continue;

      for (int timeIndex = 0; timeIndex < phase.doseTimes.length; timeIndex++) {
        if (isAlreadyTaken != null && isAlreadyTaken(day, timeIndex)) {
          continue;
        }

        final doseTime = phase.doseTimes[timeIndex];
        final scheduledAt = DateTime(
          day.year,
          day.month,
          day.day,
          doseTime.hour,
          doseTime.minute,
        );

        // 1) Pre-reminder before dose
        if (medication.reminderBeforeMinutes > 0) {
          final preTime = scheduledAt.subtract(
            Duration(minutes: medication.reminderBeforeMinutes),
          );
          if (preTime.isAfter(now)) {
            await _scheduleSingleNotification(
              id: _medicationNotificationId(
                medicationId: medication.id,
                date: day,
                timeIndex: timeIndex,
                slot: 0,
              ),
              title: 'قرب موعد دوائك: ${medication.name}',
              body:
                  'متبقي ${medication.reminderBeforeMinutes} دقيقة على جرعتك (${phase.summaryLine} • ${phase.mealTiming}).',
              triggerTime: preTime,
              details: details,
              payload: payload,
            );
          }
        }

        // 2) On-time reminder
        if (scheduledAt.isAfter(now)) {
          await _scheduleSingleNotification(
            id: _medicationNotificationId(
              medicationId: medication.id,
              date: day,
              timeIndex: timeIndex,
              slot: 1,
            ),
            title: 'حان موعد دوائك: ${medication.name}',
            body:
                'الجرعة الآن: ${phase.summaryLine} (${phase.mealTiming}). لا تنسي تأكيد أخذ الجرعة.',
            triggerTime: scheduledAt,
            details: details,
            payload: payload,
          );
        }

        // 3) Persistent follow-up reminders if missed/unconfirmed
        final repeatMins = medication.repeatReminderEveryMinutes.clamp(5, 120);
        for (int attempt = 1; attempt <= _maxFollowUpReminders; attempt++) {
          final followUpTime =
              scheduledAt.add(Duration(minutes: repeatMins * attempt));
          // Keep follow-ups within the same day
          if (followUpTime.day != day.day) break;
          if (!followUpTime.isAfter(now)) continue;

          await _scheduleSingleNotification(
            id: _medicationNotificationId(
              medicationId: medication.id,
              date: day,
              timeIndex: timeIndex,
              slot: 1 + attempt,
            ),
            title: 'تذكير بجرعة متأخرة: ${medication.name}',
            body:
                'هل أخذتِ جرعتك (${phase.summaryLine})؟ افتحي التطبيق لتأكيد أخذ الدواء.',
            triggerTime: followUpTime,
            details: details,
            payload: payload,
          );
        }
      }
    }
  }

  /// Cancels pre, on-time, and all follow-up reminders for a specific dose on [date].
  Future<void> cancelMedicationDoseRemindersForDay({
    required String medicationId,
    required DateTime date,
    required int timeIndex,
  }) async {
    if (!_isInitialized) return;
    final totalSlots = 2 + _maxFollowUpReminders;
    for (int slot = 0; slot < totalSlots; slot++) {
      final id = _medicationNotificationId(
        medicationId: medicationId,
        date: date,
        timeIndex: timeIndex,
        slot: slot,
      );
      try {
        await _plugin.cancel(id: id);
      } catch (e) {
        debugPrint('Failed to cancel dose reminder: $e');
      }
    }
  }

  Future<void> cancelAllMedicationReminders(MedicationModel medication) async {
    if (!_isInitialized) return;
    final today = normalizeDate(DateTime.now());
    for (int offset = 0; offset < _scheduleHorizonDays; offset++) {
      final day = today.add(Duration(days: offset));
      final phase = medication.phaseForDate(day);
      final count = phase?.doseTimes.length ?? 4;
      for (int timeIndex = 0; timeIndex < count; timeIndex++) {
        await cancelMedicationDoseRemindersForDay(
          medicationId: medication.id,
          date: day,
          timeIndex: timeIndex,
        );
      }
    }
  }
}
