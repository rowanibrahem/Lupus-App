import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/labs/data/models/lab_models.dart';
import 'package:lupus_app/features/labs/presentation/view_models/lab_view_model.dart';

void showMyLabBookingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _MyLabBookingsSheet(),
  );
}

class _MyLabBookingsSheet extends StatelessWidget {
  const _MyLabBookingsSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = LabViewModel.instance;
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
            final items = vm.bookings;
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
                        l10n.myLabBookingsTitle,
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
                              Icons.biotech_outlined,
                              color: primary,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noLabBookingsYet,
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
                        final b = items[index];
                        final isHome =
                            b.sampleMethod == LabSampleMethod.homeSample;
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
                                      b.displayTestName(l10n.isArabic),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                  ),
                                  if (b.appliedDiscountPercent > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.successBg(context),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '-${b.appliedDiscountPercent}%',
                                        style: Styles.text10BlackW600(context)
                                            .copyWith(
                                          color: AppColors.successText(context),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${b.displayLabName(l10n.isArabic)} • ${l10n.formatDate(b.bookingDate)} • ${b.timeSlot}',
                                style: Styles.text12GrayW400(context),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    isHome
                                        ? Icons.home_outlined
                                        : Icons.local_hospital_outlined,
                                    size: 16,
                                    color: primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isHome
                                        ? l10n.homeSampleOption
                                        : l10n.branchVisitOption,
                                    style: Styles.text11PrimaryW600(context),
                                  ),
                                  const Spacer(),
                                  Text(
                                    l10n.priceEgp(b.finalPriceEgp),
                                    style: Styles.text12BlackW700(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton.icon(
                                  onPressed: () {
                                    vm.cancelBooking(b.id);
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.labBookingCancelledSnack,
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
                                        .copyWith(color: AppColors.errorColor),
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
