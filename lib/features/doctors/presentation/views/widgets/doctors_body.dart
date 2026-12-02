import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_model.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/add_doctor_review_sheet.dart';
import 'package:lupus_app/features/doctors/presentation/views/widgets/doctor_card.dart';

class DoctorsBody extends StatefulWidget {
  const DoctorsBody({super.key});

  @override
  State<DoctorsBody> createState() => _DoctorsBodyState();
}

class _DoctorsBodyState extends State<DoctorsBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = DoctorViewModel.instance.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCityPickerSheet(BuildContext context) {
    final l10n = context.l10n;
    final vm = DoctorViewModel.instance;
    final primary = AppColors.primary(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.scaffoldBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border(sheetContext),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.chooseCityTitle,
                  style: Styles.text16BlackW700(sheetContext),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.public_rounded, color: primary),
                  title: Text(
                    l10n.allCitiesLabel,
                    style: Styles.text14BlackW700(sheetContext),
                  ),
                  trailing: vm.selectedCityAr == null
                      ? Icon(Icons.check_circle_rounded, color: primary)
                      : null,
                  onTap: () {
                    vm.setSelectedCity(null);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                ...vm.availableCities.map((city) {
                  final selected = vm.selectedCityAr == city.ar;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.location_city_rounded,
                      color: selected
                          ? primary
                          : AppColors.textSecondary(sheetContext),
                    ),
                    title: Text(
                      l10n.isArabic ? city.ar : city.en,
                      style: Styles.text14BlackW700(sheetContext),
                    ),
                    trailing: selected
                        ? Icon(Icons.check_circle_rounded, color: primary)
                        : null,
                    onTap: () {
                      vm.setSelectedCity(city.ar);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String _specLabel(AppLocalizations l10n, DoctorSpecialty spec) {
    switch (spec) {
      case DoctorSpecialty.all:
        return l10n.specAll;
      case DoctorSpecialty.rheumatology:
        return l10n.specRheumatology;
      case DoctorSpecialty.internalMedicine:
        return l10n.specInternal;
      case DoctorSpecialty.nephrology:
        return l10n.specNephrology;
      case DoctorSpecialty.dermatology:
        return l10n.specDermatology;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = DoctorViewModel.instance;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final doctors = vm.filteredDoctors;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      8,
                      horizontalPadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // City Banner
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [
                                      primary.withValues(alpha: 0.22),
                                      AppColors.deepBlue,
                                    ]
                                  : [
                                      const Color(0xFFF3F0FA),
                                      const Color(0xFFEBE4FA),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.yourCityLabel,
                                      style: Styles.text10GrayW500(context),
                                    ),
                                    Text(
                                      vm.selectedCityLabel(
                                        l10n.isArabic,
                                        l10n.allCitiesLabel,
                                      ),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _showCityPickerSheet(context),
                                icon: Icon(
                                  Icons.tune_rounded,
                                  size: 16,
                                  color: primary,
                                ),
                                label: Text(
                                  l10n.changeCityLabel,
                                  style: Styles.text11PrimaryW600(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Search Bar
                        TextField(
                          controller: _searchController,
                          onChanged: vm.setSearchQuery,
                          style: Styles.textStyle14(context).copyWith(
                            color: AppColors.textPrimary(context),
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.doctorsSearchHint,
                            filled: true,
                            fillColor: isDark
                                ? AppColors.deepBlue
                                : AppColors.lavenderCard(context),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: primary,
                              size: 22,
                            ),
                            suffixIcon: vm.searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      vm.setSearchQuery('');
                                    },
                                    icon: Icon(
                                      Icons.close_rounded,
                                      color: AppColors.textSecondary(context),
                                      size: 20,
                                    ),
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.subtleBorder(context),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.subtleBorder(context),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: primary,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Specialty & Online Filter Chips
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              ...DoctorSpecialty.values.map((spec) {
                                final selected = vm.selectedSpecialty == spec;
                                return Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(
                                      _specLabel(l10n, spec),
                                      style: Styles.text12W500(context)
                                          .copyWith(
                                        color: selected
                                            ? Colors.white
                                            : AppColors.textPrimary(context),
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    selected: selected,
                                    showCheckmark: false,
                                    selectedColor: primary,
                                    backgroundColor: isDark
                                        ? AppColors.deepBlue
                                        : AppColors.lavenderCard(context),
                                    side: BorderSide(
                                      color: selected
                                          ? primary
                                          : AppColors.subtleBorder(context),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    onSelected: (_) => vm.setSpecialty(spec),
                                  ),
                                );
                              }),
                              FilterChip(
                                label: Text(
                                  l10n.filterOnlineOnly,
                                  style: Styles.text12W500(context).copyWith(
                                    color: vm.onlineOnly
                                        ? Colors.white
                                        : AppColors.textPrimary(context),
                                    fontWeight: vm.onlineOnly
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                selected: vm.onlineOnly,
                                showCheckmark: false,
                                selectedColor: AppColors.cyan,
                                backgroundColor: isDark
                                    ? AppColors.deepBlue
                                    : AppColors.lavenderCard(context),
                                side: BorderSide(
                                  color: vm.onlineOnly
                                      ? AppColors.cyan
                                      : AppColors.subtleBorder(context),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                onSelected: (_) => vm.toggleOnlineOnly(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Sort Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${doctors.length} ${l10n.serviceDoctors}',
                              style: Styles.text12GrayW400(context).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Flexible(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _SortPill(
                                      label: l10n.sortTopRated,
                                      selected: vm.sortMode ==
                                          DoctorSortMode.topRated,
                                      onTap: () => vm
                                          .setSortMode(DoctorSortMode.topRated),
                                    ),
                                    const SizedBox(width: 6),
                                    _SortPill(
                                      label: l10n.sortLowestFee,
                                      selected: vm.sortMode ==
                                          DoctorSortMode.lowestFee,
                                      onTap: () => vm.setSortMode(
                                        DoctorSortMode.lowestFee,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    _SortPill(
                                      label: l10n.sortMostExperienced,
                                      selected: vm.sortMode ==
                                          DoctorSortMode.mostExperienced,
                                      onTap: () => vm.setSortMode(
                                        DoctorSortMode.mostExperienced,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),

                if (doctors.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.medical_services_outlined,
                                size: 32,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.noDoctorsFound,
                              style: Styles.text14BlackW700(context),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                vm.resetFilters();
                              },
                              child: Text(l10n.resetFiltersBtn),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      28,
                    ),
                    sliver: SliverList.separated(
                      itemCount: doctors.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final doctor = doctors[index];
                        return DoctorCard(
                          doctor: doctor,
                          onOpenProfile: () => Navigator.of(context).pushNamed(
                            Routes.doctorDetails,
                            arguments: doctor.id,
                          ),
                          onRate: () => showAddDoctorReviewSheet(
                            context,
                            doctor: doctor,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SortPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? primary : AppColors.subtleBorder(context),
          ),
        ),
        child: Text(
          label,
          style: Styles.text10BlackW600(context).copyWith(
            color: selected ? primary : AppColors.textSecondary(context),
          ),
        ),
      ),
    );
  }
}
