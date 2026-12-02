import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_reservation_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

void showPharmacyReservationsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => const _PharmacyReservationsSheet(),
  );
}

class _PharmacyReservationsSheet extends StatelessWidget {
  const _PharmacyReservationsSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = PharmacyViewModel.instance;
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
            final items = vm.reservations;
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
                        l10n.myReservationsTitle,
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
                              Icons.shopping_bag_outlined,
                              color: primary,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noReservationsYet,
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
                        final res = items[index];
                        final isDelivery =
                            res.fulfillment == ReservationFulfillment.delivery;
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
                                      res.displayMedicineName(l10n.isArabic),
                                      style: Styles.text14BlackW700(context),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.successBg(context),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      res.status == ReservationStatus.ready
                                          ? l10n.reservationStatusReady
                                          : l10n.reservationStatusConfirmed,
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
                                '${res.displayPharmacyName(l10n.isArabic)} • ${res.strength}',
                                style: Styles.text12GrayW400(context),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    isDelivery
                                        ? Icons.delivery_dining_rounded
                                        : Icons.storefront_rounded,
                                    size: 16,
                                    color: primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isDelivery
                                        ? l10n.homeDeliveryOption
                                        : l10n.pickupFromPharmacy,
                                    style: Styles.text11PrimaryW600(context),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'x${res.quantity} • ${l10n.priceEgp(res.totalPriceEgp)}',
                                    style: Styles.text12BlackW700(context),
                                  ),
                                ],
                              ),
                              if (res.deliveryAddress != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  res.deliveryAddress!,
                                  style: Styles.text11GrayW500(context),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton.icon(
                                  onPressed: () {
                                    vm.cancelReservation(res.id);
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.reservationCancelledSnack,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: AppColors.errorColor,
                                  ),
                                  label: Text(
                                    l10n.cancelReservationBtn,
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
