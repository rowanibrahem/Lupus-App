import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/home/data/models/home_service_model.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/modern_service_card.dart';

class AllServicesBody extends StatefulWidget {
  const AllServicesBody({super.key});

  @override
  State<AllServicesBody> createState() => _AllServicesBodyState();
}

class _AllServicesBodyState extends State<AllServicesBody> {
  final TextEditingController _searchController = TextEditingController();
  ServiceCategory _selectedCategory = ServiceCategory.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n, ServiceCategory category) {
    switch (category) {
      case ServiceCategory.all:
        return l10n.categoryAll;
      case ServiceCategory.health:
        return l10n.categoryHealth;
      case ServiceCategory.support:
        return l10n.categorySupport;
      case ServiceCategory.wellness:
        return l10n.categoryWellness;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth > 700 ? 28.0 : 16.0;

    final allServices = HomeServiceModel.buildAll(context);
    final normalizedQuery = _query.trim().toLowerCase();
    final filteredServices = allServices.where((service) {
      final matchesCategory = _selectedCategory == ServiceCategory.all ||
          service.category == _selectedCategory;
      final matchesQuery = normalizedQuery.isEmpty ||
          service.title.toLowerCase().contains(normalizedQuery) ||
          service.subtitle.toLowerCase().contains(normalizedQuery);
      return matchesCategory && matchesQuery;
    }).toList();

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
                    Text(
                      l10n.allServicesSubtitle,
                      style: Styles.text12GrayW400(context).copyWith(
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Modern search bar
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: Styles.textStyle14(context).copyWith(
                        color: AppColors.textPrimary(context),
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.searchServicesHint,
                        filled: true,
                        fillColor: isDark
                            ? AppColors.deepBlue
                            : AppColors.lavenderCard(context),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: primary,
                          size: 22,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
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
                          borderSide: BorderSide(color: primary, width: 1.4),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Category Filter Chips
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: ServiceCategory.values.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = ServiceCategory.values[index];
                          final isSelected = _selectedCategory == category;
                          return ChoiceChip(
                            label: Text(
                              _categoryLabel(l10n, category),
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
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            if (filteredServices.isEmpty)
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
                            Icons.search_off_rounded,
                            size: 32,
                            color: primary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.noServicesFound,
                          style: Styles.text14BlackW700(context),
                          textAlign: TextAlign.center,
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
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.crossAxisExtent;
                    int crossAxisCount = 2;
                    if (availableWidth >= 820) {
                      crossAxisCount = 4;
                    } else if (availableWidth >= 560) {
                      crossAxisCount = 3;
                    }

                    const spacing = 14.0;
                    final itemWidth =
                        (availableWidth - ((crossAxisCount - 1) * spacing)) /
                            crossAxisCount;
                    const desiredHeight = 158.0;
                    final aspectRatio =
                        (itemWidth / desiredHeight).clamp(0.85, 1.35);

                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: spacing,
                        crossAxisSpacing: spacing,
                        childAspectRatio: aspectRatio,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => ModernServiceCard(
                          service: filteredServices[index],
                        ),
                        childCount: filteredServices.length,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
