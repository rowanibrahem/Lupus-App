import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/features/symptom_tracker/data/models/symptom_log_model.dart';
import 'package:uuid/uuid.dart';

enum SymptomChartRange {
  week,
  month,
}

class SymptomTrackerViewModel extends ChangeNotifier {
  SymptomTrackerViewModel._();

  static final SymptomTrackerViewModel instance = SymptomTrackerViewModel._();

  final Uuid _uuid = const Uuid();
  final List<SymptomLogModel> _logs = [];

  DateTime _selectedDate = normalizeSymptomDate(DateTime.now());
  DateTime _displayedMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);
  SymptomChartRange _chartRange = SymptomChartRange.week;

  List<SymptomLogModel> get logs {
    final sorted = List<SymptomLogModel>.from(_logs)
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return List.unmodifiable(sorted);
  }

  bool get isEmpty => _logs.isEmpty;
  DateTime get selectedDate => _selectedDate;
  DateTime get displayedMonth => _displayedMonth;
  SymptomChartRange get chartRange => _chartRange;

  void selectDate(DateTime date) {
    final normalized = normalizeSymptomDate(date);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    _displayedMonth = DateTime(normalized.year, normalized.month, 1);
    notifyListeners();
  }

  void changeDisplayedMonth(int deltaMonths) {
    _displayedMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + deltaMonths,
      1,
    );
    notifyListeners();
  }

  void setChartRange(SymptomChartRange range) {
    if (_chartRange == range) return;
    _chartRange = range;
    notifyListeners();
  }

  SymptomLogModel? getById(String id) {
    for (final log in _logs) {
      if (log.id == id) return log;
    }
    return null;
  }

  SymptomLogModel addLog({
    required DateTime dateTime,
    required int severity,
    required List<SymptomType> symptoms,
    List<String> customSymptoms = const [],
    List<SymptomTrigger> triggers = const [],
    MedicationAdherence medicationAdherence = MedicationAdherence.yes,
    String? notes,
  }) {
    final entry = SymptomLogModel(
      id: _uuid.v4(),
      dateTime: dateTime,
      severity: severity.clamp(1, 5),
      symptoms: List<SymptomType>.from(symptoms),
      customSymptoms: customSymptoms
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      triggers: List<SymptomTrigger>.from(triggers),
      medicationAdherence: medicationAdherence,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );
    _logs.add(entry);
    _selectedDate = normalizeSymptomDate(dateTime);
    _displayedMonth = DateTime(dateTime.year, dateTime.month, 1);
    notifyListeners();
    return entry;
  }

  void updateLog(SymptomLogModel updated) {
    final index = _logs.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    _logs[index] = updated;
    notifyListeners();
  }

  void deleteLog(String id) {
    _logs.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  List<SymptomLogModel> logsForDate(DateTime date) {
    final target = normalizeSymptomDate(date);
    final items = _logs.where((e) => e.normalizedDate == target).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return items;
  }

  int? maxSeverityForDate(DateTime date) {
    final dayLogs = logsForDate(date);
    if (dayLogs.isEmpty) return null;
    return dayLogs.map((e) => e.severity).reduce((a, b) => a > b ? a : b);
  }

  double? avgSeverityForDate(DateTime date) {
    final dayLogs = logsForDate(date);
    if (dayLogs.isEmpty) return null;
    final sum = dayLogs.fold<int>(0, (acc, e) => acc + e.severity);
    return sum / dayLogs.length;
  }

  /// Days of the current week starting from Saturday (matching Arabic UI: س ح ن ث ر خ ج)
  List<DateTime> get currentWeekDays {
    final anchor = normalizeSymptomDate(DateTime.now());
    final daysSinceSaturday = (anchor.weekday % 7 + 1) % 7;
    final saturday = anchor.subtract(Duration(days: daysSinceSaturday));
    return List.generate(7, (i) => saturday.add(Duration(days: i)));
  }

  List<DateTime> get displayedMonthDays {
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    return List.generate(
      daysInMonth,
      (i) => DateTime(_displayedMonth.year, _displayedMonth.month, i + 1),
    );
  }

  /// Leading empty cells before the 1st of [displayedMonth] assuming Saturday is column 0
  int get displayedMonthLeadingEmptyCells {
    final firstWeekday = _displayedMonth.weekday; // Mon=1..Sat=6, Sun=7
    return (firstWeekday % 7 + 1) % 7;
  }

  SymptomPeriodSummary computeSummary({
    required int days,
    required AppLocalizations l10n,
  }) {
    final today = normalizeSymptomDate(DateTime.now());
    final start = today.subtract(Duration(days: days - 1));
    final periodLogs = _logs
        .where((e) =>
            !e.normalizedDate.isBefore(start) &&
            !e.normalizedDate.isAfter(today))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    if (periodLogs.isEmpty) {
      return const SymptomPeriodSummary(
        totalLogs: 0,
        averageSeverity: 0,
        flareDaysCount: 0,
        adherencePercentage: 0,
        trend: SymptomTrendDirection.notEnoughData,
        topSymptoms: [],
        topTriggers: [],
        logs: [],
      );
    }

    final avgSeverity =
        periodLogs.fold<int>(0, (acc, e) => acc + e.severity) /
            periodLogs.length;

    final flareDays = <DateTime>{};
    for (final log in periodLogs) {
      if (log.isFlare) {
        flareDays.add(log.normalizedDate);
      }
    }

    double adherenceScore = 0;
    for (final log in periodLogs) {
      if (log.medicationAdherence == MedicationAdherence.yes) {
        adherenceScore += 1.0;
      } else if (log.medicationAdherence == MedicationAdherence.partial) {
        adherenceScore += 0.5;
      }
    }
    final adherencePct = ((adherenceScore / periodLogs.length) * 100).round();

    // Frequency maps
    final symptomCounts = <String, int>{};
    final triggerCounts = <SymptomTrigger, int>{};
    for (final log in periodLogs) {
      for (final s in log.symptoms) {
        final key = s.label(l10n);
        symptomCounts[key] = (symptomCounts[key] ?? 0) + 1;
      }
      for (final custom in log.customSymptoms) {
        symptomCounts[custom] = (symptomCounts[custom] ?? 0) + 1;
      }
      for (final t in log.triggers) {
        triggerCounts[t] = (triggerCounts[t] ?? 0) + 1;
      }
    }

    final sortedSymptoms = symptomCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedTriggers = triggerCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Trend calculation: compare recent half vs earlier half of entries (or previous period)
    final trend = _computeTrend(periodLogs, start, days);

    return SymptomPeriodSummary(
      totalLogs: periodLogs.length,
      averageSeverity: avgSeverity,
      flareDaysCount: flareDays.length,
      adherencePercentage: adherencePct,
      trend: trend,
      topSymptoms: sortedSymptoms,
      topTriggers: sortedTriggers,
      logs: periodLogs,
    );
  }

  SymptomTrendDirection _computeTrend(
    List<SymptomLogModel> periodLogs,
    DateTime periodStart,
    int days,
  ) {
    if (periodLogs.length < 2) {
      return SymptomTrendDirection.notEnoughData;
    }

    // Check previous period first if available
    final prevStart = periodStart.subtract(Duration(days: days));
    final prevEnd = periodStart.subtract(const Duration(days: 1));
    final prevLogs = _logs
        .where((e) =>
            !e.normalizedDate.isBefore(prevStart) &&
            !e.normalizedDate.isAfter(prevEnd))
        .toList();

    double earlierAvg;
    double recentAvg;

    if (prevLogs.isNotEmpty) {
      earlierAvg =
          prevLogs.fold<int>(0, (acc, e) => acc + e.severity) / prevLogs.length;
      recentAvg = periodLogs.fold<int>(0, (acc, e) => acc + e.severity) /
          periodLogs.length;
    } else {
      // Split chronological logs into earlier half vs recent half
      final chronological = List<SymptomLogModel>.from(periodLogs)
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      final mid = chronological.length ~/ 2;
      final earlier = chronological.sublist(0, mid);
      final recent = chronological.sublist(mid);
      earlierAvg =
          earlier.fold<int>(0, (acc, e) => acc + e.severity) / earlier.length;
      recentAvg =
          recent.fold<int>(0, (acc, e) => acc + e.severity) / recent.length;
    }

    final diff = recentAvg - earlierAvg;
    if (diff <= -0.35) return SymptomTrendDirection.improving;
    if (diff >= 0.35) return SymptomTrendDirection.worsening;
    return SymptomTrendDirection.stable;
  }

  String buildDoctorReportText({
    required int days,
    required AppLocalizations l10n,
  }) {
    final summary = computeSummary(days: days, l10n: l10n);
    final buffer = StringBuffer();

    final periodLabel = days == 7
        ? l10n.last7Days
        : days == 30
            ? l10n.last30Days
            : l10n.last90Days;

    buffer.writeln('${l10n.doctorReportTitle} - $periodLabel');
    buffer.writeln('────────────────────────');

    if (summary.totalLogs == 0) {
      buffer.writeln(l10n.noDataForPeriod);
      return buffer.toString();
    }

    final trendLabel = switch (summary.trend) {
      SymptomTrendDirection.improving => l10n.trendImproving,
      SymptomTrendDirection.stable => l10n.trendStable,
      SymptomTrendDirection.worsening => l10n.trendWorsening,
      SymptomTrendDirection.notEnoughData => l10n.trendNotEnoughData,
    };

    buffer.writeln('${l10n.healthTrendTitle}: $trendLabel');
    buffer.writeln(
      '${l10n.avgSeverityLabel}: ${summary.averageSeverity.toStringAsFixed(1)} / 5',
    );
    buffer.writeln('${l10n.flareDaysLabel}: ${summary.flareDaysCount}');
    buffer.writeln(
      '${l10n.medAdherenceRateLabel}: ${summary.adherencePercentage}%',
    );
    buffer.writeln('${l10n.totalLogsLabel}: ${summary.totalLogs}');

    if (summary.topSymptoms.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('${l10n.mostFrequentSymptoms}:');
      for (final entry in summary.topSymptoms.take(6)) {
        buffer.writeln(
          '• ${entry.key}: ${l10n.timesCountLabel(entry.value)}',
        );
      }
    }

    if (summary.topTriggers.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('${l10n.commonTriggersTitle}:');
      for (final entry in summary.topTriggers.take(4)) {
        buffer.writeln(
          '• ${entry.key.label(l10n)}: ${l10n.timesCountLabel(entry.value)}',
        );
      }
    }

    buffer.writeln('');
    buffer.writeln('${l10n.allRecordedLogs}:');
    for (final log in summary.logs) {
      final dateStr = l10n.formatDate(log.dateTime);
      final timeStr = l10n.formatTime(log.timeOfDay);
      final symStr = log.allSymptomLabels(l10n).join('، ');
      final sevStr =
          '${log.severity}/5 (${SymptomSeverityStyle.label(log.severity, l10n)})';
      buffer.writeln('• $dateStr ($timeStr) | $sevStr | $symStr');
      if (log.notes != null && log.notes!.isNotEmpty) {
        buffer.writeln('  ${l10n.symptomNotesLabel}: ${log.notes}');
      }
    }

    return buffer.toString();
  }
}
