import 'package:flutter/material.dart';

enum UserRole {
  patient,
  doctor,
  pharmacy,
  patientFamily,
  organization,
}

extension UserRoleX on UserRole {
  String get labelAr {
    switch (this) {
      case UserRole.patient:
        return 'مريض';
      case UserRole.doctor:
        return 'طبيب';
      case UserRole.pharmacy:
        return 'صيدلية';
      case UserRole.patientFamily:
        return 'أهل المريض';
      case UserRole.organization:
        return 'جمعية';
    }
  }

  String get labelEn {
    switch (this) {
      case UserRole.patient:
        return 'Patient';
      case UserRole.doctor:
        return 'Doctor';
      case UserRole.pharmacy:
        return 'Pharmacy';
      case UserRole.patientFamily:
        return 'Patient Family';
      case UserRole.organization:
        return 'Association';
    }
  }

  String localizedLabel(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return isEn ? labelEn : labelAr;
  }

  IconData get icon {
    switch (this) {
      case UserRole.patient:
        return Icons.person_outline_rounded;
      case UserRole.doctor:
        return Icons.medical_services_outlined;
      case UserRole.pharmacy:
        return Icons.local_pharmacy_outlined;
      case UserRole.patientFamily:
        return Icons.family_restroom_rounded;
      case UserRole.organization:
        return Icons.volunteer_activism_outlined;
    }
  }
}
