import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';

DateTime normalizeSymptomDate(DateTime date) =>
    DateTime(date.year, date.month, date.day);

enum SymptomType {
  skinRash,
  fever,
  headache,
  shortnessOfBreath,
  fatigue,
  jointPain,
  swelling,
  raynauds,
  generalMalaise,
  moodAnxiety,
  mouthUlcers,
  hairLoss,
  sunSensitivity,
  chestPain,
}

extension SymptomTypeX on SymptomType {
  bool get isPrimary => const {
        SymptomType.skinRash,
        SymptomType.fever,
        SymptomType.headache,
        SymptomType.shortnessOfBreath,
        SymptomType.fatigue,
        SymptomType.jointPain,
      }.contains(this);

  IconData get icon {
    switch (this) {
      case SymptomType.skinRash:
        return Icons.healing_rounded;
      case SymptomType.fever:
        return Icons.thermostat_rounded;
      case SymptomType.headache:
        return Icons.psychology_alt_rounded;
      case SymptomType.shortnessOfBreath:
        return Icons.air_rounded;
      case SymptomType.fatigue:
        return Icons.bedtime_rounded;
      case SymptomType.jointPain:
        return Icons.accessibility_new_rounded;
      case SymptomType.swelling:
        return Icons.water_drop_rounded;
      case SymptomType.raynauds:
        return Icons.ac_unit_rounded;
      case SymptomType.generalMalaise:
        return Icons.sick_rounded;
      case SymptomType.moodAnxiety:
        return Icons.mood_bad_rounded;
      case SymptomType.mouthUlcers:
        return Icons.medical_information_rounded;
      case SymptomType.hairLoss:
        return Icons.spa_rounded;
      case SymptomType.sunSensitivity:
        return Icons.wb_sunny_rounded;
      case SymptomType.chestPain:
        return Icons.monitor_heart_rounded;
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case SymptomType.skinRash:
        return l10n.symSkinRash;
      case SymptomType.fever:
        return l10n.symFever;
      case SymptomType.headache:
        return l10n.symHeadache;
      case SymptomType.shortnessOfBreath:
        return l10n.symShortnessBreath;
      case SymptomType.fatigue:
        return l10n.symFatigue;
      case SymptomType.jointPain:
        return l10n.symJointPain;
      case SymptomType.swelling:
        return l10n.symSwelling;
      case SymptomType.raynauds:
        return l10n.symRaynauds;
      case SymptomType.generalMalaise:
        return l10n.symGeneralMalaise;
      case SymptomType.moodAnxiety:
        return l10n.symMoodAnxiety;
      case SymptomType.mouthUlcers:
        return l10n.symMouthUlcers;
      case SymptomType.hairLoss:
        return l10n.symHairLoss;
      case SymptomType.sunSensitivity:
        return l10n.symSunSensitivity;
      case SymptomType.chestPain:
        return l10n.symChestPain;
    }
  }
}

enum SymptomTrigger {
  sunExposure,
  stress,
  poorSleep,
  physicalExertion,
  weatherChange,
  missedMedication,
}

extension SymptomTriggerX on SymptomTrigger {
  IconData get icon {
    switch (this) {
      case SymptomTrigger.sunExposure:
        return Icons.wb_sunny_outlined;
      case SymptomTrigger.stress:
        return Icons.bolt_rounded;
      case SymptomTrigger.poorSleep:
        return Icons.nights_stay_outlined;
      case SymptomTrigger.physicalExertion:
        return Icons.directions_run_rounded;
      case SymptomTrigger.weatherChange:
        return Icons.cloud_outlined;
      case SymptomTrigger.missedMedication:
        return Icons.medication_outlined;
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case SymptomTrigger.sunExposure:
        return l10n.triggerSun;
      case SymptomTrigger.stress:
        return l10n.triggerStress;
      case SymptomTrigger.poorSleep:
        return l10n.triggerPoorSleep;
      case SymptomTrigger.physicalExertion:
        return l10n.triggerExertion;
      case SymptomTrigger.weatherChange:
        return l10n.triggerWeather;
      case SymptomTrigger.missedMedication:
        return l10n.triggerMissedMed;
    }
  }
}

enum MedicationAdherence {
  yes,
  partial,
  no,
}

extension MedicationAdherenceX on MedicationAdherence {
  String label(AppLocalizations l10n) {
    switch (this) {
      case MedicationAdherence.yes:
        return l10n.adherenceYes;
      case MedicationAdherence.partial:
        return l10n.adherencePartial;
      case MedicationAdherence.no:
        return l10n.adherenceNo;
    }
  }

  Color color(BuildContext context) {
    switch (this) {
      case MedicationAdherence.yes:
        return AppColors.successText(context);
      case MedicationAdherence.partial:
        return AppColors.warningText(context);
      case MedicationAdherence.no:
        return AppColors.errorColor;
    }
  }

  Color bgColor(BuildContext context) {
    switch (this) {
      case MedicationAdherence.yes:
        return AppColors.successBg(context);
      case MedicationAdherence.partial:
        return AppColors.warningBg(context);
      case MedicationAdherence.no:
        return AppColors.errorBg(context);
    }
  }

  IconData get icon {
    switch (this) {
      case MedicationAdherence.yes:
        return Icons.check_circle_rounded;
      case MedicationAdherence.partial:
        return Icons.timelapse_rounded;
      case MedicationAdherence.no:
        return Icons.cancel_rounded;
    }
  }
}

enum SymptomTrendDirection {
  improving,
  stable,
  worsening,
  notEnoughData,
}

class SymptomSeverityStyle {
  static String label(int level, AppLocalizations l10n) {
    switch (level) {
      case 1:
        return l10n.severityNone;
      case 2:
        return l10n.severityMild;
      case 3:
        return l10n.severityModerate;
      case 4:
        return l10n.severitySevere;
      case 5:
      default:
        return l10n.severityFlare;
    }
  }

  static Color color(int level, BuildContext context) {
    switch (level) {
      case 1:
        return AppColors.successText(context);
      case 2:
        return const Color(0xFF0891B2);
      case 3:
        return AppColors.warningText(context);
      case 4:
        return const Color(0xFFEA580C);
      case 5:
      default:
        return AppColors.errorColor;
    }
  }

  static Color bgColor(int level, BuildContext context) {
    final isDark = AppColors.isDark(context);
    switch (level) {
      case 1:
        return AppColors.successBg(context);
      case 2:
        return isDark ? const Color(0xFF0F3542) : const Color(0xFFE0F2FE);
      case 3:
        return AppColors.warningBg(context);
      case 4:
        return isDark ? const Color(0xFF422112) : const Color(0xFFFFEDD5);
      case 5:
      default:
        return AppColors.errorBg(context);
    }
  }
}

class SymptomLogModel {
  final String id;
  final DateTime dateTime;
  final int severity; // 1..5
  final List<SymptomType> symptoms;
  final List<String> customSymptoms;
  final List<SymptomTrigger> triggers;
  final MedicationAdherence medicationAdherence;
  final String? notes;

  const SymptomLogModel({
    required this.id,
    required this.dateTime,
    required this.severity,
    required this.symptoms,
    this.customSymptoms = const [],
    this.triggers = const [],
    this.medicationAdherence = MedicationAdherence.yes,
    this.notes,
  });

  DateTime get normalizedDate => normalizeSymptomDate(dateTime);

  TimeOfDay get timeOfDay =>
      TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);

  bool get isFlare => severity >= 4;

  IconData get primaryIcon =>
      symptoms.isNotEmpty ? symptoms.first.icon : Icons.favorite_rounded;

  List<String> allSymptomLabels(AppLocalizations l10n) {
    final labels = <String>[
      ...symptoms.map((s) => s.label(l10n)),
      ...customSymptoms,
    ];
    if (labels.isEmpty) {
      return [SymptomSeverityStyle.label(severity, l10n)];
    }
    return labels;
  }

  String primaryTitle(AppLocalizations l10n) {
    final labels = allSymptomLabels(l10n);
    if (labels.length == 1) return labels.first;
    return '${labels.first} +${labels.length - 1}';
  }

  SymptomLogModel copyWith({
    String? id,
    DateTime? dateTime,
    int? severity,
    List<SymptomType>? symptoms,
    List<String>? customSymptoms,
    List<SymptomTrigger>? triggers,
    MedicationAdherence? medicationAdherence,
    String? notes,
  }) {
    return SymptomLogModel(
      id: id ?? this.id,
      dateTime: dateTime ?? this.dateTime,
      severity: severity ?? this.severity,
      symptoms: symptoms ?? this.symptoms,
      customSymptoms: customSymptoms ?? this.customSymptoms,
      triggers: triggers ?? this.triggers,
      medicationAdherence: medicationAdherence ?? this.medicationAdherence,
      notes: notes ?? this.notes,
    );
  }
}

class SymptomPeriodSummary {
  final int totalLogs;
  final double averageSeverity;
  final int flareDaysCount;
  final int adherencePercentage;
  final SymptomTrendDirection trend;
  final List<MapEntry<String, int>> topSymptoms;
  final List<MapEntry<SymptomTrigger, int>> topTriggers;
  final List<SymptomLogModel> logs;

  const SymptomPeriodSummary({
    required this.totalLogs,
    required this.averageSeverity,
    required this.flareDaysCount,
    required this.adherencePercentage,
    required this.trend,
    required this.topSymptoms,
    required this.topTriggers,
    required this.logs,
  });
}
