import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/nutrition/presentation/views/widgets/nutrition_ai_tab.dart';
import 'package:lupus_app/features/nutrition/presentation/views/widgets/nutrition_desserts_tab.dart';
import 'package:lupus_app/features/nutrition/presentation/views/widgets/nutrition_guide_tab.dart';

class NutritionView extends StatefulWidget {
  const NutritionView({super.key});

  @override
  State<NutritionView> createState() => _NutritionViewState();
}

class _NutritionViewState extends State<NutritionView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);

    final tabs = [
      (icon: Icons.auto_awesome_rounded, label: l10n.tabAiNutrition),
      (icon: Icons.fact_check_outlined, label: l10n.tabAllowedAvoid),
      (icon: Icons.cake_outlined, label: l10n.tabHealthyDesserts),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.nutritionTitle),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF0E1E32), Color(0xFF122334)]
                : const [Color(0xFFFAFFFC), Color(0xFFF2FBF6)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                // Modern Emerald-Purple Gradient Hero Banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: isDark
                            ? const [Color(0xFF065F46), Color(0xFF3B1D7A)]
                            : const [Color(0xFF059669), Color(0xFF10B981)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF059669).withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.nutritionHeroTitle,
                          style: Styles.text16WhiteW700(context),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l10n.nutritionHeroSub,
                          style: Styles.text12WhiteW400(context).copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Modern Pill Tab Bar
                SizedBox(
                  height: 44,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    dividerColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    indicatorPadding: const EdgeInsets.symmetric(vertical: 2),
                    indicator: BoxDecoration(
                      color: const Color(0xFF059669),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textPrimary(context),
                    labelStyle: Styles.text12W500(context).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: tabs
                        .map(
                          (t) => Tab(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(t.icon, size: 16),
                                  const SizedBox(width: 6),
                                  Text(t.label),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: const [
                      NutritionAiTab(),
                      NutritionGuideTab(),
                      NutritionDessertsTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
