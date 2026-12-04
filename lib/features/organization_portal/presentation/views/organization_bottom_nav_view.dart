import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/organization_portal/presentation/views/organization_cases_view.dart';
import 'package:lupus_app/features/organization_portal/presentation/views/organization_contributions_chat_view.dart';
import 'package:lupus_app/features/organization_portal/presentation/views/organization_dashboard_view.dart';
import 'package:lupus_app/features/organization_portal/presentation/views/organization_profile_settings_view.dart';

class OrganizationBottomNavView extends StatefulWidget {
  const OrganizationBottomNavView({super.key});

  @override
  State<OrganizationBottomNavView> createState() =>
      _OrganizationBottomNavViewState();
}

class _OrganizationBottomNavViewState extends State<OrganizationBottomNavView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    final screens = [
      OrganizationDashboardView(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
      ),
      const OrganizationCasesView(),
      const OrganizationContributionsChatView(),
      const OrganizationProfileSettingsView(),
    ];

    final navItems = [
      _OrgNavItem(
        label: l10n.tr('الرئيسية', 'Home'),
        icon: Icons.dashboard_rounded,
        outlinedIcon: Icons.dashboard_outlined,
      ),
      _OrgNavItem(
        label: l10n.tr('الحالات', 'Cases'),
        icon: Icons.volunteer_activism_rounded,
        outlinedIcon: Icons.volunteer_activism_outlined,
      ),
      _OrgNavItem(
        label: l10n.tr('المساهمات', 'Donors'),
        icon: Icons.forum_rounded,
        outlinedIcon: Icons.forum_outlined,
      ),
      _OrgNavItem(
        label: l10n.tr('الجمعية', 'Profile'),
        icon: Icons.account_balance_rounded,
        outlinedIcon: Icons.account_balance_outlined,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                height: 66,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDark
                        ? AppColors.indigoDark
                        : primary.withValues(alpha: 0.12),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : primary)
                          .withValues(alpha: isDark ? 0.35 : 0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(navItems.length, (index) {
                    final item = navItems[index];
                    final isSelected = _currentIndex == index;
                    final inactiveColor = AppColors.textSecondary(context);
                    final activeColor = isDark ? AppColors.whiteSoft : primary;

                    return GestureDetector(
                      onTap: () {
                        if (_currentIndex != index) {
                          setState(() => _currentIndex = index);
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: isSelected ? 14 : 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary.withValues(alpha: isDark ? 0.28 : 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSelected ? item.icon : item.outlinedIcon,
                              size: 23,
                              color: isSelected ? activeColor : inactiveColor,
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: isSelected
                                  ? Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                          start: 6),
                                      child: Text(
                                        item.label,
                                        style: Styles.text12W500(context)
                                            .copyWith(
                                          color: activeColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrgNavItem {
  final String label;
  final IconData icon;
  final IconData outlinedIcon;

  const _OrgNavItem({
    required this.label,
    required this.icon,
    required this.outlinedIcon,
  });
}
