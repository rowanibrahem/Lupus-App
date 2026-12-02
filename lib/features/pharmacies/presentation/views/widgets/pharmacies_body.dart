import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacy_card.dart';

class PharmaciesBody extends StatefulWidget {
  const PharmaciesBody({super.key});

  @override
  State<PharmaciesBody> createState() => _PharmaciesBodyState();
}

class _PharmaciesBodyState extends State<PharmaciesBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = PharmacyViewModel.instance.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAreaPickerSheet(BuildContext context) {
    final l10n = context.l10n;
    final vm = PharmacyViewModel.instance;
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
                  l10n.chooseAreaTitle,
                  style: Styles.text16BlackW700(sheetContext),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.public_rounded, color: primary),
                  title: Text(
                    l10n.areaAll,
                    style: Styles.text14BlackW700(sheetContext),
                  ),
                  trailing: vm.selectedAreaAr == null
                      ? Icon(Icons.check_circle_rounded, color: primary)
                      : null,
                  onTap: () {
                    vm.setSelectedArea(null);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                ...vm.availableAreas.map((area) {
                  final isSelected = vm.selectedAreaAr == area.ar;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: isSelected
                          ? primary
                          : AppColors.textSecondary(sheetContext),
                    ),
                    title: Text(
                      l10n.isArabic ? area.ar : area.en,
                      style: Styles.text14BlackW700(sheetContext),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle_rounded, color: primary)
                        : null,
                    onTap: () {
                      vm.setSelectedArea(area.ar);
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

  String _filterLabel(AppLocalizations l10n, PharmacyQuickFilter filter) {
    switch (filter) {
      case PharmacyQuickFilter.all:
        return l10n.filterAll;
      case PharmacyQuickFilter.openNow:
        return l10n.filterOpenNow;
      case PharmacyQuickFilter.open24Hours:
        return l10n.filter24Hours;
      case PharmacyQuickFilter.hasDelivery:
        return l10n.filterDelivery;
      case PharmacyQuickFilter.lupusMeds:
        return l10n.filterLupusMeds;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final vm = PharmacyViewModel.instance;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final pharmacies = vm.filteredPharmacies;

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
                        // Location Strip Banner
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
                                  Icons.my_location_rounded,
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
                                      l10n.currentLocationLabel,
                                      style: Styles.text10GrayW500(context),
                                    ),
                                    Text(
                                      vm.selectedAreaLabel(
                                        l10n.isArabic,
                                        l10n.areaAll,
                                      ),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _showAreaPickerSheet(context),
                                icon: Icon(
                                  Icons.tune_rounded,
                                  size: 16,
                                  color: primary,
                                ),
                                label: Text(
                                  l10n.changeAreaLabel,
                                  style: Styles.text11PrimaryW600(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Search Bar (Pharmacy or Medicine)
                        TextField(
                          controller: _searchController,
                          onChanged: vm.setSearchQuery,
                          style: Styles.textStyle14(context).copyWith(
                            color: AppColors.textPrimary(context),
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.pharmaciesSearchHint,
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

                        // Quick Filter Chips
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: PharmacyQuickFilter.values.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final filter = PharmacyQuickFilter.values[index];
                              final isSelected = vm.quickFilter == filter;
                              return ChoiceChip(
                                label: Text(
                                  _filterLabel(l10n, filter),
                                  style: Styles.text12W500(context).copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary(context),
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                selected: isSelected,
                                showCheckmark: false,
                                selectedColor: primary,
                                backgroundColor: isDark
                                    ? AppColors.deepBlue
                                    : AppColors.lavenderCard(context),
                                side: BorderSide(
                                  color: isSelected
                                      ? primary
                                      : AppColors.subtleBorder(context),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                onSelected: (_) => vm.setQuickFilter(filter),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Sort Toggle Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${pharmacies.length} ${l10n.servicePharmacies}',
                              style: Styles.text12GrayW400(context).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Row(
                              children: [
                                _SortPill(
                                  label: l10n.sortNearest,
                                  selected:
                                      vm.sortMode == PharmacySortMode.nearest,
                                  onTap: () =>
                                      vm.setSortMode(PharmacySortMode.nearest),
                                ),
                                const SizedBox(width: 8),
                                _SortPill(
                                  label: l10n.sortTopRated,
                                  selected:
                                      vm.sortMode == PharmacySortMode.topRated,
                                  onTap: () =>
                                      vm.setSortMode(PharmacySortMode.topRated),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),

                // Empty State or Pharmacy Cards
                if (pharmacies.isEmpty)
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
                                Icons.local_pharmacy_outlined,
                                size: 32,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.noPharmaciesFound,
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
                      itemCount: pharmacies.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final pharmacy = pharmacies[index];
                        return PharmacyCard(
                          pharmacy: pharmacy,
                          searchQuery: vm.searchQuery,
                          onBrowseMeds: () => Navigator.of(context).pushNamed(
                            Routes.pharmacyDetails,
                            arguments: pharmacy.id,
                          ),
                          onChat: () => Navigator.of(context).pushNamed(
                            Routes.pharmacyChat,
                            arguments: {'pharmacyId': pharmacy.id},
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
          color: selected
              ? primary.withValues(alpha: 0.14)
              : Colors.transparent,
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
