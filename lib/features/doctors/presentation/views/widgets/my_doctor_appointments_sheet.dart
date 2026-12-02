import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/doctors/data/models/doctor_appointment_model.dart';
import 'package:lupus_app/features/doctors/presentation/view_models/doctor_view_model.dart';

void showMyDoctorAppointmentsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _MyDoctorAppointmentsSheet(),
  );
}

class _MyDoctorAppointmentsSheet extends StatelessWidget {
  const _MyDoctorAppointmentsSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = DoctorViewModel.instance;
    final primary = AppColors.primary(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.88,
      builder: (_, scrollController) {
        return ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final items = vm.appointments;
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.myAppointmentsTitle,
                        style: Styles.text16BlackW700(context),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (items.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.calendar_month_outlined,
                              color: primary,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noAppointmentsYet,
                            style: Styles.text14BlackW700(context),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final appt = items[index];
                        final isOnline = appt.consultationType ==
                            DoctorConsultationType.online;
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.lavenderCard(context),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.subtleBorder(context),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      appt.displayDoctorName(l10n.isArabic),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.successBg(context),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      isOnline
                                          ? l10n.onlineAvailableBadge
                                          : l10n.clinicVisitBadge,
                                      style: Styles.text10BlackW600(context)
                                          .copyWith(
                                        color: AppColors.successText(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${l10n.formatDate(appt.appointmentDate)} • ${appt.timeSlot} • ${appt.displayCity(l10n.isArabic)}',
                                style: Styles.text12GrayW400(context),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.priceEgp(appt.feeEgp),
                                    style: Styles.text12BlackW700(context)
                                        .copyWith(color: primary),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      vm.cancelAppointment(appt.id);
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.appointmentCancelledSnack,
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                    },
                                    icon: const Icon(
                                      Icons.cancel_outlined,
                                      size: 16,
                                      color: AppColors.errorColor,
                                    ),
                                    label: Text(
                                      l10n.cancelAppointmentBtn,
                                      style: Styles.text11GrayW500(context)
                                          .copyWith(
                                        color: AppColors.errorColor,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
