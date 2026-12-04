import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/labs/presentation/view_models/lab_view_model.dart';
import 'package:lupus_app/features/labs/presentation/views/widgets/add_lab_review_sheet.dart';
import 'package:lupus_app/features/labs/presentation/views/widgets/lab_card.dart';
import 'package:lupus_app/features/labs/presentation/views/widgets/my_lab_bookings_sheet.dart';

class LabsView extends StatefulWidget {
  const LabsView({super.key});

  @override
  State<LabsView> createState() => _LabsViewState();
}

class _LabsViewState extends State<LabsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = LabViewModel.instance.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCityPickerSheet(BuildContext context) {
    final l10n = context.l10n;
    final vm = LabViewModel.instance;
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

  String _filterLabel(AppLocalizations l10n, LabQuickFilter f) {
    switch (f) {
      case LabQuickFilter.all:
        return l10n.filterAll;
      case LabQuickFilter.partnerDiscount:
        return l10n.filterPartnerDiscount;
      case LabQuickFilter.homeSample:
        return l10n.filterHomeSample;
      case LabQuickFilter.openNow:
        return l10n.filterOpenNow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = LabViewModel.instance;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: l10n.labsTitle,
        actions: [
          ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final count = vm.bookings.length;
              return IconButton(
                onPressed: () => showMyLabBookingsSheet(context),
                tooltip: l10n.myLabBookingsTitle,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.event_note_outlined,
                      color: AppColors.textPrimary(context),
                      size: 24,
                    ),
                    if (count > 0)
                      PositionedDirectional(
                        end: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final labs = vm.filteredLabs;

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
                          // Partner Discounts Hero Banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: isDark
                                    ? const [
                                        Color(0xFF0E4F66),
                                        Color(0xFF4C1D95),
                                      ]
                                    : const [
                                        Color(0xFF0891B2),
                                        Color(0xFF7C3AED),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.discount_rounded,
                                    color: Color(0xFFFDE68A),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.partnerLabsBannerTitle,
                                        style: Styles.text13WhiteW600(context)
                                            .copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        l10n.partnerLabsBannerSub,
                                        style: Styles.text12WhiteW400(context)
                                            .copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // City Selector Banner
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lavenderCard(context),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: primary.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                  onPressed: () =>
                                      _showCityPickerSheet(context),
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
                          const SizedBox(height: 12),

                          // Search Bar
                          TextField(
                            controller: _searchController,
                            onChanged: vm.setSearchQuery,
                            style: Styles.textStyle14(context).copyWith(
                              color: AppColors.textPrimary(context),
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.labsSearchHint,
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
                                        size: 18,
                                        color:
                                            AppColors.textSecondary(context),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Filter Chips
                          SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: LabQuickFilter.values.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final f = LabQuickFilter.values[index];
                                final selected = vm.quickFilter == f;
                                return ChoiceChip(
                                  label: Text(
                                    _filterLabel(l10n, f),
                                    style: Styles.text12W500(context).copyWith(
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
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  onSelected: (_) => vm.setQuickFilter(f),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Sort Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${labs.length} ${l10n.serviceLabs}',
                                style: Styles.text12GrayW400(context).copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Flexible(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _LabSortPill(
                                        label: l10n.sortHighestDiscount,
                                        selected: vm.sortMode ==
                                            LabSortMode.highestDiscount,
                                        onTap: () => vm.setSortMode(
                                          LabSortMode.highestDiscount,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _LabSortPill(
                                        label: l10n.sortTopRated,
                                        selected: vm.sortMode ==
                                            LabSortMode.topRated,
                                        onTap: () => vm.setSortMode(
                                          LabSortMode.topRated,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _LabSortPill(
                                        label: l10n.sortNearest,
                                        selected:
                                            vm.sortMode == LabSortMode.nearest,
                                        onTap: () => vm.setSortMode(
                                          LabSortMode.nearest,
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

                  if (labs.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.noLabsFound,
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
                        itemCount: labs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final lab = labs[index];
                          return LabCard(
                            lab: lab,
                            onOpenDetails: () =>
                                Navigator.of(context).pushNamed(
                              Routes.labDetails,
                              arguments: lab.id,
                            ),
                            onRate: () =>
                                showAddLabReviewSheet(context, lab: lab),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LabSortPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LabSortPill({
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
