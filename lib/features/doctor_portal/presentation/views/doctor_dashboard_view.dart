import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/patient_medical_profile_view.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/widgets/create_therapy_session_sheet.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/widgets/doctor_pricing_schedule_sheet.dart';
import 'package:lupus_app/features/psychological_support/presentation/manager/psychological_support_cubit.dart';

class DoctorDashboardView extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const DoctorDashboardView({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: BlocBuilder<DoctorPortalCubit, DoctorPortalState>(
        builder: (context, state) {
          final todayBookings = state.bookings
              .where((b) =>
                  b.isToday &&
                  (b.status == BookingStatus.pending ||
                      b.status == BookingStatus.confirmed))
              .toList();

          final groupSessionsCount = context
              .watch<PsychologicalSupportCubit>()
              .state
              .groupSessions
              .length;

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
                              Icons.medical_services_rounded,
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
                                  l10n.tr('أهلاً بك، ${state.profile.name}',
                                      'Welcome, ${state.profile.name}'),
                                  style: Styles.text16WhiteW700(context),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.profile.specialty,
                                  style: Styles.text12WhiteW400(context),
                                ),
                              ],
                            ),
                          ),
                          if (state.pricingSchedule.offersFreeConsultation)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: Colors.amberAccent,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.tr('طبيب داعم', 'Supporter'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              state.isAvailable
                                  ? Icons.check_circle_rounded
                                  : Icons.pause_circle_filled_rounded,
                              color: state.isAvailable
                                  ? Colors.greenAccent
                                  : Colors.orangeAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.isAvailable
                                    ? l10n.tr(
                                        'متاح لاستقبال الحجوزات والاستشارات الآن',
                                        'Available for bookings & consultations now',
                                      )
                                    : l10n.tr(
                                        'الحجوزات متوقفة مؤقتاً',
                                        'Bookings are temporarily paused',
                                      ),
                                style: Styles.text12WhiteW400(context).copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Switch(
                              value: state.isAvailable,
                              activeThumbColor: Colors.white,
                              activeTrackColor: Colors.greenAccent.shade700,
                              onChanged: (v) => context
                                  .read<DoctorPortalCubit>()
                                  .toggleAvailability(v),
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
                    // Free Consultation Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderCard(context),
                        borderRadius: BorderRadius.circular(18),
                        border: isDark
                            ? Border.all(color: AppColors.indigoDark)
                            : Border.all(color: primary.withValues(alpha: 0.15)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.volunteer_activism_rounded,
                                  color: primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.tr('الاستشارة المجانية الأسبوعية',
                                          'Weekly Free Consultation'),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    Text(
                                      state.pricingSchedule.offersFreeConsultation
                                          ? l10n.tr(
                                              'متبقي ${state.pricingSchedule.remainingFreeThisWeek} من ${state.pricingSchedule.weeklyFreeLimit} استشارات هذا الأسبوع',
                                              '${state.pricingSchedule.remainingFreeThisWeek} of ${state.pricingSchedule.weeklyFreeLimit} remaining this week',
                                            )
                                          : l10n.tr(
                                              'فعّلها لمساعدة المرضى والحصول على شارة طبيب داعم',
                                              'Enable to help patients & earn the Supporter badge',
                                            ),
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: state
                                    .pricingSchedule.offersFreeConsultation,
                                activeThumbColor: primary,
                                onChanged: (v) => context
                                    .read<DoctorPortalCubit>()
                                    .toggleFreeConsultation(v),
                              ),
                            ],
                          ),
                          if (state.pricingSchedule.offersFreeConsultation) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.tr('الحد الأسبوعي للاستشارات المجانية:',
                                      'Weekly free consultations limit:'),
                                  style: Styles.text12W500(context),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => context
                                          .read<DoctorPortalCubit>()
                                          .updateWeeklyFreeLimit(state
                                                  .pricingSchedule
                                                  .weeklyFreeLimit -
                                              1),
                                      icon: const Icon(
                                          Icons.remove_circle_outline),
                                      color: primary,
                                    ),
                                    Text(
                                      '${state.pricingSchedule.weeklyFreeLimit}',
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => context
                                          .read<DoctorPortalCubit>()
                                          .updateWeeklyFreeLimit(state
                                                  .pricingSchedule
                                                  .weeklyFreeLimit +
                                              1),
                                      icon:
                                          const Icon(Icons.add_circle_outline),
                                      color: primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4 Quick Stats Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.55,
                      children: [
                        _StatCard(
                          icon: Icons.calendar_today_rounded,
                          value: '${state.todayBookingsCount}',
                          label: l10n.tr('حجوزات اليوم', "Today's Bookings"),
                          color: primary,
                          onTap: () => onNavigateTab?.call(1),
                        ),
                        _StatCard(
                          icon: Icons.question_answer_outlined,
                          value: '${state.pendingInquiriesCount}',
                          label: l10n.tr('استفسارات جديدة', 'New Inquiries'),
                          color: AppColors.warningColor,
                          onTap: () => onNavigateTab?.call(2),
                        ),
                        _StatCard(
                          icon: Icons.groups_rounded,
                          value: '$groupSessionsCount',
                          label: l10n.tr('جلسات علاجية', 'Therapy Sessions'),
                          color: AppColors.cyan,
                          onTap: () => onNavigateTab?.call(2),
                        ),
                        _StatCard(
                          icon: Icons.star_rounded,
                          value: '${state.profile.rating}',
                          label: l10n.tr(
                            'التقييم (${state.profile.reviewsCount})',
                            'Rating (${state.profile.reviewsCount})',
                          ),
                          color: AppColors.successColor,
                          onTap: () => onNavigateTab?.call(3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Quick Actions
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                showCreateTherapySessionSheet(context),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.add_circle_outline, size: 18),
                            label: Text(
                              l10n.tr('إنشاء جلسة علاجية', 'New Session'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                showDoctorPricingScheduleSheet(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.tune_rounded, size: 18),
                            label: Text(
                              l10n.tr('الأسعار والمواعيد', 'Pricing & Hours'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Today's Upcoming Appointments
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.tr('مواعيد اليوم القادمة',
                              "Today's Appointments"),
                          style: Styles.text16BlackW700(context),
                        ),
                        TextButton(
                          onPressed: () => onNavigateTab?.call(1),
                          child: Text(
                            l10n.tr('عرض الكل', 'View All'),
                            style: Styles.text11PrimaryW600(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (todayBookings.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderCard(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            l10n.tr('لا توجد مواعيد قادمة اليوم',
                                'No upcoming appointments today'),
                            style: Styles.text12Gray(context),
                          ),
                        ),
                      )
                    else
                      ...todayBookings.map(
                        (booking) => _TodayBookingCard(booking: booking),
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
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

class _TodayBookingCard extends StatelessWidget {
  final DoctorBookingItem booking;

  const _TodayBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: AssetImage(booking.patientAvatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.patientName,
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(booking.mode.icon, size: 14, color: primary),
                        const SizedBox(width: 4),
                        Text(
                          '${booking.mode.label(l10n.isArabic)} • ${booking.timeLabel}',
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                booking.priceEgp == 0
                    ? l10n.tr('مجاني', 'Free')
                    : l10n.tr('${booking.priceEgp} ج.م', '${booking.priceEgp} EGP'),
                style: Styles.text12BlackW700(context).copyWith(color: primary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (booking.status == BookingStatus.pending) ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context
                        .read<DoctorPortalCubit>()
                        .updateBookingStatus(
                            booking.id, BookingStatus.confirmed),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(l10n.tr('قبول', 'Accept'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context
                        .read<DoctorPortalCubit>()
                        .updateBookingStatus(
                            booking.id, BookingStatus.rejected),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      foregroundColor: AppColors.errorColor,
                      side: const BorderSide(color: AppColors.errorColor),
                    ),
                    child: Text(l10n.tr('رفض', 'Decline'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ] else
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PatientMedicalProfileView(
                            patientId: booking.patientId,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.badge_outlined, size: 16),
                    label: Text(
                      l10n.tr('عرض بروفايل المريض', 'View Patient Profile'),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
