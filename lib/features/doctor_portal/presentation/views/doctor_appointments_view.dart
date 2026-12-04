import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctor_portal/data/models/doctor_portal_models.dart';
import 'package:lupus_app/features/doctor_portal/presentation/manager/doctor_portal_cubit.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/doctor_patient_chat_view.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/patient_medical_profile_view.dart';
import 'package:lupus_app/features/doctor_portal/presentation/views/widgets/doctor_pricing_schedule_sheet.dart';

class DoctorAppointmentsView extends StatefulWidget {
  const DoctorAppointmentsView({super.key});

  @override
  State<DoctorAppointmentsView> createState() => _DoctorAppointmentsViewState();
}

class _DoctorAppointmentsViewState extends State<DoctorAppointmentsView> {
  BookingStatus _selectedStatus = BookingStatus.pending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('الحجوزات والمرضى', 'Appointments & Patients')),
        actions: [
          TextButton.icon(
            onPressed: () => showDoctorPricingScheduleSheet(context),
            icon: Icon(Icons.tune_rounded, size: 18, color: primary),
            label: Text(
              l10n.tr('الأسعار والمواعيد', 'Pricing & Hours'),
              style: Styles.text11PrimaryW600(context),
            ),
          ),
        ],
      ),
      body: BlocBuilder<DoctorPortalCubit, DoctorPortalState>(
        builder: (context, state) {
          final filtered = state.bookings
              .where((b) => b.status == _selectedStatus)
              .toList();

          return Column(
            children: [
              // Summary bar of current prices
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        isDark ? Border.all(color: AppColors.indigoDark) : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _PriceMini(
                        label: l10n.tr('عيادة', 'Clinic'),
                        price: l10n.tr(
                          '${state.pricingSchedule.clinicPrice} ج.م',
                          '${state.pricingSchedule.clinicPrice} EGP',
                        ),
                      ),
                      _PriceMini(
                        label: l10n.tr('فيديو', 'Video'),
                        price: l10n.tr(
                          '${state.pricingSchedule.onlineVideoPrice} ج.م',
                          '${state.pricingSchedule.onlineVideoPrice} EGP',
                        ),
                      ),
                      _PriceMini(
                        label: l10n.tr('شات', 'Chat'),
                        price: l10n.tr(
                          '${state.pricingSchedule.onlineChatPrice} ج.م',
                          '${state.pricingSchedule.onlineChatPrice} EGP',
                        ),
                      ),
                      _PriceMini(
                        label: l10n.tr('مجانية', 'Free'),
                        price: state.pricingSchedule.offersFreeConsultation
                            ? '${state.pricingSchedule.remainingFreeThisWeek}/${state.pricingSchedule.weeklyFreeLimit}'
                            : l10n.tr('متوقفة', 'Off'),
                      ),
                    ],
                  ),
                ),
              ),

              // Filter Tabs: Pending | Confirmed | Completed
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    BookingStatus.pending,
                    BookingStatus.confirmed,
                    BookingStatus.completed,
                  ].map((status) {
                    final selected = _selectedStatus == status;
                    final count = state.bookings
                        .where((b) => b.status == status)
                        .length;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: primary,
                          backgroundColor: AppColors.lavenderCard(context),
                          label: Center(
                            child: Text(
                              '${status.label(l10n.isArabic)} ($count)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary(context),
                              ),
                            ),
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedStatus = status),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // Bookings List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          l10n.tr(
                            'لا توجد حجوزات في قسم "${_selectedStatus.labelAr}"',
                            'No bookings in "${_selectedStatus.labelEn}"',
                          ),
                          style: Styles.text12Gray(context),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) =>
                            _BookingDetailCard(booking: filtered[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PriceMini extends StatelessWidget {
  final String label;
  final String price;

  const _PriceMini({required this.label, required this.price});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Styles.text11GrayW500(context)),
        const SizedBox(height: 2),
        Text(price, style: Styles.text12BlackW700(context)),
      ],
    );
  }
}

class _BookingDetailCard extends StatelessWidget {
  final DoctorBookingItem booking;

  const _BookingDetailCard({required this.booking});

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
        borderRadius: BorderRadius.circular(18),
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
                radius: 24,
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
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(booking.mode.icon, size: 14, color: primary),
                        const SizedBox(width: 4),
                        Text(
                          '${booking.mode.label(l10n.isArabic)} • ${booking.dateLabel} - ${booking.timeLabel}',
                          style: Styles.text11GrayW500(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: booking.priceEgp == 0
                      ? AppColors.successBg(context)
                      : primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  booking.priceEgp == 0
                      ? l10n.tr('مجانية', 'Free')
                      : l10n.tr(
                          '${booking.priceEgp} ج.م', '${booking.priceEgp} EGP'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: booking.priceEgp == 0
                        ? AppColors.successText(context)
                        : primary,
                  ),
                ),
              ),
            ],
          ),
          if (booking.patientNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                booking.patientNote,
                style: Styles.text12GrayW400(context),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Profile + Post-Booking Chat buttons
          Row(
            children: [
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
                    l10n.tr('بروفايل المريض والأدوية', 'Patient & Meds'),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DoctorPatientChatView(
                          patientId: booking.patientId,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: Text(
                    l10n.tr('محادثة المريض', 'Chat Patient'),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ),

          // Status actions
          if (booking.status == BookingStatus.pending) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context
                        .read<DoctorPortalCubit>()
                        .updateBookingStatus(
                            booking.id, BookingStatus.confirmed),
                    child: Text(l10n.tr('قبول الحجز', 'Accept Booking'),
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
                      foregroundColor: AppColors.errorColor,
                      side: const BorderSide(color: AppColors.errorColor),
                    ),
                    child: Text(l10n.tr('رفض', 'Decline'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          ] else if (booking.status == BookingStatus.confirmed) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context
                    .read<DoctorPortalCubit>()
                    .updateBookingStatus(booking.id, BookingStatus.completed),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(
                  l10n.tr('تحديد كمكتمل (تم الكشف)', 'Mark as Completed'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
