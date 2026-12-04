import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_reservation_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';
import 'package:lupus_app/features/pharmacy_portal/presentation/views/pharmacy_dashboard_view.dart';
import 'package:lupus_app/features/pharmacy_portal/presentation/views/pharmacy_inventory_view.dart';
import 'package:lupus_app/features/pharmacy_portal/presentation/views/pharmacy_orders_chat_view.dart';
import 'package:lupus_app/features/pharmacy_portal/presentation/views/pharmacy_profile_settings_view.dart';

class PharmacyBottomNavView extends StatefulWidget {
  const PharmacyBottomNavView({super.key});

  @override
  State<PharmacyBottomNavView> createState() => _PharmacyBottomNavViewState();
}

class _PharmacyBottomNavViewState extends State<PharmacyBottomNavView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);

    final screens = [
      PharmacyDashboardView(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
        onAddMedicineTap: () {
          setState(() => _currentIndex = 1);
          showAddEditMedicineSheet(context);
        },
      ),
      const PharmacyInventoryView(),
      const PharmacyOrdersChatView(),
      const PharmacyProfileSettingsView(),
    ];

    final navItems = [
      _PharmacyNavItem(
        label: l10n.tr('الرئيسية', 'Home'),
        icon: Icons.dashboard_rounded,
        outlinedIcon: Icons.dashboard_outlined,
      ),
      _PharmacyNavItem(
        label: l10n.tr('الأدوية', 'Inventory'),
        icon: Icons.medication_rounded,
        outlinedIcon: Icons.medication_outlined,
      ),
      _PharmacyNavItem(
        label: l10n.tr('الطلبات', 'Orders'),
        icon: Icons.receipt_long_rounded,
        outlinedIcon: Icons.receipt_long_outlined,
      ),
      _PharmacyNavItem(
        label: l10n.tr('الصيدلية', 'Pharmacy'),
        icon: Icons.storefront_rounded,
        outlinedIcon: Icons.storefront_outlined,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: PharmacyViewModel.instance,
        builder: (context, _) {
          final vm = PharmacyViewModel.instance;
          final pendingOrdersCount = vm
              .ordersForPharmacy(vm.myPharmacy.id)
              .where((o) =>
                  o.status == ReservationStatus.pending ||
                  o.status == ReservationStatus.confirmed)
              .length;

          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    height: 66,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
                        final activeColor =
                            isDark ? AppColors.whiteSoft : primary;
                        final showOrdersBadge =
                            index == 2 && pendingOrdersCount > 0;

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
                                  ? primary.withValues(
                                      alpha: isDark ? 0.28 : 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      isSelected
                                          ? item.icon
                                          : item.outlinedIcon,
                                      size: 23,
                                      color: isSelected
                                          ? activeColor
                                          : inactiveColor,
                                    ),
                                    if (showOrdersBadge)
                                      PositionedDirectional(
                                        top: -6,
                                        end: -8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.errorColor,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '$pendingOrdersCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  child: isSelected
                                      ? Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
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
          );
        },
      ),
    );
  }
}

class _PharmacyNavItem {
  final String label;
  final IconData icon;
  final IconData outlinedIcon;

  const _PharmacyNavItem({
    required this.label,
    required this.icon,
    required this.outlinedIcon,
  });
}
