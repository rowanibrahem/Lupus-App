import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_reservation_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

class PharmacyDashboardView extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onAddMedicineTap;

  const PharmacyDashboardView({
    super.key,
    this.onNavigateTab,
    this.onAddMedicineTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: AnimatedBuilder(
        animation: PharmacyViewModel.instance,
        builder: (context, _) {
          final vm = PharmacyViewModel.instance;
          final pharmacy = vm.myPharmacy;
          final orders = vm.ordersForPharmacy(pharmacy.id);
          final pendingOrders = orders
              .where((o) =>
                  o.status == ReservationStatus.pending ||
                  o.status == ReservationStatus.confirmed)
              .toList();
          final availableMeds = pharmacy.medicines
              .where((m) => m.availability == MedicineAvailability.inStock)
              .length;
          final lowOrOutMeds = pharmacy.medicines
              .where((m) => m.availability != MedicineAvailability.inStock)
              .length;
          final chatCount =
              vm.messagesForPharmacy(pharmacy, isArabic: l10n.isArabic).length;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    MediaQuery.paddingOf(context).top + 16,
                    20,
                    24,
                  ),
                  decoration: Styles.primaryGradientDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            child: const Icon(
                              Icons.local_pharmacy_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pharmacy.displayName(l10n.isArabic),
                                  style: Styles.text16WhiteW700(context),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pharmacy.displayPharmacist(l10n.isArabic),
                                  style: Styles.text12WhiteW400(context),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.amberAccent,
                                  size: 15,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${pharmacy.rating}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              pharmacy.isOpenNow
                                  ? Icons.storefront_rounded
                                  : Icons.lock_clock_outlined,
                              color: pharmacy.isOpenNow
                                  ? Colors.greenAccent
                                  : Colors.orangeAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pharmacy.isOpenNow
                                    ? l10n.tr(
                                        'الصيدلية مفتوحة وتستقبل الطلبات الآن',
                                        'Pharmacy is open & accepting orders',
                                      )
                                    : l10n.tr(
                                        'الصيدلية مغلقة حالياً',
                                        'Pharmacy is currently closed',
                                      ),
                                style: Styles.text12WhiteW400(context).copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Switch(
                              value: pharmacy.isOpenNow,
                              activeThumbColor: Colors.white,
                              activeTrackColor: Colors.greenAccent.shade700,
                              onChanged: (v) => vm.updatePharmacyProfile(
                                pharmacy.copyWith(isOpenNow: v),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.55,
                      children: [
                        _StatTile(
                          icon: Icons.receipt_long_rounded,
                          value: '${pendingOrders.length}',
                          label: l10n.tr('طلبات جديدة', 'New Orders'),
                          color: primary,
                          onTap: () => onNavigateTab?.call(2),
                        ),
                        _StatTile(
                          icon: Icons.medication_rounded,
                          value: '$availableMeds',
                          label: l10n.tr('أدوية متوفرة', 'In Stock'),
                          color: AppColors.successColor,
                          onTap: () => onNavigateTab?.call(1),
                        ),
                        _StatTile(
                          icon: Icons.inventory_2_outlined,
                          value: '$lowOrOutMeds',
                          label: l10n.tr('نواقص / محدود', 'Low / Out'),
                          color: AppColors.warningColor,
                          onTap: () => onNavigateTab?.call(1),
                        ),
                        _StatTile(
                          icon: Icons.chat_bubble_outline_rounded,
                          value: '$chatCount',
                          label: l10n.tr('رسائل الشات', 'Chat Messages'),
                          color: AppColors.cyan,
                          onTap: () => onNavigateTab?.call(2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: onAddMedicineTap ??
                                () => onNavigateTab?.call(1),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.add_circle_outline, size: 18),
                            label: Text(
                              l10n.tr('إضافة دواء جديد', 'Add Medicine'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => onNavigateTab?.call(2),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.assignment_outlined, size: 18),
                            label: Text(
                              l10n.tr('الطلبات والروشتات', 'Orders & Rx'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.tr('أحدث الطلبات والروشتات',
                              'Latest Orders & Prescriptions'),
                          style: Styles.text16BlackW700(context),
                        ),
                        TextButton(
                          onPressed: () => onNavigateTab?.call(2),
                          child: Text(
                            l10n.tr('عرض الكل', 'View All'),
                            style: Styles.text11PrimaryW600(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (pendingOrders.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderCard(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            l10n.tr('لا توجد طلبات جديدة حالياً',
                                'No new orders right now'),
                            style: Styles.text12Gray(context),
                          ),
                        ),
                      )
                    else
                      ...pendingOrders.take(3).map(
                        (order) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.indigoDark
                                  : AppColors.lightGrayColor,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  order.isPrescriptionOrder
                                      ? Icons.receipt_long_rounded
                                      : Icons.medication_outlined,
                                  color: primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.displayMedicineName(l10n.isArabic),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${order.patientName} • ${order.fulfillment == ReservationFulfillment.delivery ? l10n.tr('توصيل', 'Delivery') : l10n.tr('استلام', 'Pickup')}',
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => onNavigateTab?.call(2),
                                child: Text(
                                  l10n.tr('مراجعة', 'Review'),
                                  style: Styles.text11PrimaryW600(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Text(
                  value,
                  style: Styles.text20BlackW700(context).copyWith(color: color),
                ),
              ],
            ),
            Text(
              label,
              style: Styles.text12W500(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
