import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_about_tab.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_articles_tab.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_diagnosis_living_tab.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_drugs_tab.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_messages_tab.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_myths_tab.dart';
import 'package:lupus_app/features/awareness/presentation/views/widgets/awareness_shared_widgets.dart';

class AwarenessView extends StatefulWidget {
  final int initialTabIndex;

  const AwarenessView({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<AwarenessView> createState() => _AwarenessViewState();
}

class _AwarenessViewState extends State<AwarenessView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 6,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 5),
    );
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
    final primary = AppColors.primary(context);

    final tabs = [
      (icon: Icons.info_outline_rounded, label: l10n.tabAboutLupus),
      (icon: Icons.biotech_outlined, label: l10n.tabDiagnosisLiving),
      (icon: Icons.medication_outlined, label: l10n.tabDrugsGuide),
      (icon: Icons.auto_stories_outlined, label: l10n.tabArticles),
      (icon: Icons.fact_check_outlined, label: l10n.tabMythsFacts),
      (icon: Icons.favorite_border_rounded, label: l10n.tabShareMessages),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(title: l10n.awarenessTitle),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF0E1E32), Color(0xFF131936)]
                : const [Color(0xFFFDFBFF), Color(0xFFF4EEFF)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: AwarenessHeroHeader(),
                ),
                // Modern Scrollable Pill Tab Bar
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
                      color: primary,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textPrimary(context),
                    labelStyle: Styles.text12W500(context).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: Styles.text12W500(context),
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
                      AwarenessAboutTab(),
                      AwarenessDiagnosisLivingTab(),
                      AwarenessDrugsTab(),
                      AwarenessArticlesTab(),
                      AwarenessMythsTab(),
                      AwarenessMessagesTab(),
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
