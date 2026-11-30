import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lupus_app/core/constants/asset_icons.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/home/presentation/views/home_view.dart';
import 'package:lupus_app/features/medications/presentation/views/my_medications_view.dart';
import 'package:lupus_app/features/psychological_support/presentation/views/psychological_support_view.dart';
import 'package:lupus_app/features/settings/presentation/views/settings_view.dart';

class BottomNavBarView extends StatefulWidget {
  const BottomNavBarView({super.key});

  @override
  State<BottomNavBarView> createState() => _BottomNavBarViewState();
}

class _BottomNavBarViewState extends State<BottomNavBarView> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeView(),
    PsychologicalSupportView(showBackButton: false),
    MyMedicationsView(showBackButton: false),
    SettingsView(showBackButton: false),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    final navItems = [
      _NavBarItemData(
        label: l10n.navHome,
        icon: Icons.home_rounded,
        outlinedIcon: Icons.home_outlined,
      ),
      _NavBarItemData(
        label: l10n.navSupport,
        svgAsset: AssetIcons.support,
      ),
      _NavBarItemData(
        label: l10n.navMedications,
        svgAsset: AssetIcons.medicine,
      ),
      _NavBarItemData(
        label: l10n.navProfile,
        icon: Icons.person_rounded,
        outlinedIcon: Icons.person_outline_rounded,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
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
                    return _ModernNavItem(
                      item: item,
                      isSelected: isSelected,
                      onTap: () {
                        if (_currentIndex != index) {
                          setState(() => _currentIndex = index);
                        }
                      },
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

class _NavBarItemData {
  final String label;
  final IconData? icon;
  final IconData? outlinedIcon;
  final String? svgAsset;

  const _NavBarItemData({
    required this.label,
    this.icon,
    this.outlinedIcon,
    this.svgAsset,
  });
}

class _ModernNavItem extends StatelessWidget {
  final _NavBarItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModernNavItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final inactiveColor = AppColors.textSecondary(context);
    final activeColor = isDark ? AppColors.whiteSoft : primary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? primary.withValues(alpha: 0.28)
                  : primary.withValues(alpha: 0.12))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.svgAsset != null)
              SvgPicture.asset(
                item.svgAsset!,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(
                  isSelected ? activeColor : inactiveColor,
                  BlendMode.srcIn,
                ),
              )
            else
              Icon(
                isSelected ? item.icon : (item.outlinedIcon ?? item.icon),
                size: 24,
                color: isSelected ? activeColor : inactiveColor,
              ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: isSelected
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: Text(
                        item.label,
                        style: Styles.text12W500(context).copyWith(
                          color: activeColor,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
