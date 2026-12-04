import 'package:flutter/material.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';

enum ServiceCategory {
  all,
  health,
  support,
  wellness,
}

class HomeServiceModel {
  final String id;
  final String title;
  final String subtitle;
  final String? svgIcon;
  final IconData? materialIcon;
  final String? route;
  final Color accentColor;
  final ServiceCategory category;
  final bool showOnHome;

  const HomeServiceModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.svgIcon,
    this.materialIcon,
    this.route,
    required this.accentColor,
    required this.category,
    this.showOnHome = false,
  });

  bool get isAvailable => route != null;

  void open(BuildContext context) {
    if (route != null) {
      Navigator.of(context).pushNamed(route!);
      return;
    }
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.serviceComingSoonSnack(title)),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      );
  }

  static List<HomeServiceModel> buildAll(BuildContext context) {
    final l10n = context.l10n;
    return [
      HomeServiceModel(
        id: 'medications',
        title: l10n.serviceMedicine,
        subtitle: l10n.serviceMedicineSub,
        svgIcon: AssetIcons.medicine,
        route: Routes.myMedications,
        accentColor: const Color(0xFF7C3AED),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'pharmacies',
        title: l10n.servicePharmacies,
        subtitle: l10n.servicePharmaciesSub,
        svgIcon: AssetIcons.pharmacyIcon,
        route: Routes.pharmacies,
        accentColor: const Color(0xFF0D9488),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'tests',
        title: l10n.serviceTests,
        subtitle: l10n.serviceTestsSub,
        svgIcon: AssetIcons.tahalil,
        route: Routes.medicalTest,
        accentColor: const Color(0xFF0891B2),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'labs',
        title: l10n.serviceLabs,
        subtitle: l10n.serviceLabsSub,
        materialIcon: Icons.biotech_rounded,
        route: Routes.labs,
        accentColor: const Color(0xFF0E7490),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'care_store',
        title: l10n.serviceCareStore,
        subtitle: l10n.serviceCareStoreSub,
        materialIcon: Icons.wb_sunny_outlined,
        route: Routes.careStore,
        accentColor: const Color(0xFFF59E0B),
        category: ServiceCategory.wellness,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'mental_support',
        title: l10n.serviceMentalSupport,
        subtitle: l10n.serviceMentalSupportSub,
        svgIcon: AssetIcons.support,
        route: Routes.psychologicalSupport,
        accentColor: const Color(0xFFDB2777),
        category: ServiceCategory.support,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'friends',
        title: l10n.serviceFriends,
        subtitle: l10n.serviceFriendsSub,
        svgIcon: AssetIcons.friendsIcon,
        route: Routes.friends,
        accentColor: const Color(0xFF4F46E5),
        category: ServiceCategory.support,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'communities',
        title: l10n.serviceCommunities,
        subtitle: l10n.serviceCommunitiesSub,
        svgIcon: AssetIcons.charityIcon,
        route: Routes.communitySupport,
        accentColor: const Color(0xFF059669),
        category: ServiceCategory.support,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'religion',
        title: l10n.serviceReligion,
        subtitle: l10n.serviceReligionSub,
        svgIcon: AssetIcons.mosque,
        route: Routes.religion,
        accentColor: const Color(0xFFD97706),
        category: ServiceCategory.wellness,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'awareness',
        title: l10n.serviceAwareness,
        subtitle: l10n.serviceAwarenessSub,
        svgIcon: AssetIcons.brain,
        route: Routes.awareness,
        accentColor: const Color(0xFF9333EA),
        category: ServiceCategory.wellness,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'symptoms',
        title: l10n.serviceSymptoms,
        subtitle: l10n.serviceSymptomsSub,
        materialIcon: Icons.thermostat_rounded,
        route: Routes.symptomTracker,
        accentColor: const Color(0xFFE11D48),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'diary',
        title: l10n.serviceDiary,
        subtitle: l10n.serviceDiarySub,
        materialIcon: Icons.book_rounded,
        route: Routes.diary,
        accentColor: const Color(0xFF6366F1),
        category: ServiceCategory.wellness,
        showOnHome: false,
      ),
      HomeServiceModel(
        id: 'diet',
        title: l10n.serviceDiet,
        subtitle: l10n.serviceDietSub,
        materialIcon: Icons.restaurant_menu_rounded,
        route: Routes.nutrition,
        accentColor: const Color(0xFF16A34A),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
      HomeServiceModel(
        id: 'doctors',
        title: l10n.serviceDoctors,
        subtitle: l10n.serviceDoctorsSub,
        svgIcon: AssetIcons.doctorIcon,
        route: Routes.doctors,
        accentColor: const Color(0xFF0284C7),
        category: ServiceCategory.health,
        showOnHome: true,
      ),
    ];
  }
}
