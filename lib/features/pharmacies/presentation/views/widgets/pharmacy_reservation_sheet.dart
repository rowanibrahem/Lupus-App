import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_model.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_reservation_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

void showReserveMedicineSheet(
  BuildContext context, {
  required PharmacyModel pharmacy,
  required PharmacyMedicineModel medicine,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.scaffoldBg(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _ReserveMedicineSheet(
      pharmacy: pharmacy,
      medicine: medicine,
    ),
  );
}

class _ReserveMedicineSheet extends StatefulWidget {
  final PharmacyModel pharmacy;
  final PharmacyMedicineModel medicine;

  const _ReserveMedicineSheet({
    required this.pharmacy,
    required this.medicine,
  });

  @override
  State<_ReserveMedicineSheet> createState() => _ReserveMedicineSheetState();
}

class _ReserveMedicineSheetState extends State<_ReserveMedicineSheet> {
  ReservationFulfillment _fulfillment = ReservationFulfillment.pickup;
  int _quantity = 1;
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.pharmacy.hasDelivery) {
      _fulfillment = ReservationFulfillment.delivery;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _estimatedTotal {
    final medsTotal = widget.medicine.priceEgp * _quantity;
    final delivery = _fulfillment == ReservationFulfillment.delivery
        ? widget.pharmacy.deliveryFeeEgp
        : 0.0;
    return medsTotal + delivery;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isAr = l10n.isArabic;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.reserveMedicineTitle,
              style: Styles.text16BlackW700(context),
            ),
            const SizedBox(height: 12),

            // Medicine Summary Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.subtleBorder(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.medicine.displayName(isAr),
                    style: Styles.text14BlackW700(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.pharmacy.displayName(isAr)} • ${widget.medicine.strength}',
                    style: Styles.text12GrayW400(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Fulfillment Selector
            Text(
              l10n.receiveMethodLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _FulfillmentTile(
                    icon: Icons.storefront_rounded,
                    label: l10n.pickupFromPharmacy,
                    selected: _fulfillment == ReservationFulfillment.pickup,
                    onTap: () => setState(
                      () => _fulfillment = ReservationFulfillment.pickup,
                    ),
                  ),
                ),
                if (widget.pharmacy.hasDelivery) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FulfillmentTile(
                      icon: Icons.delivery_dining_rounded,
                      label: l10n.homeDeliveryOption,
                      selected: _fulfillment == ReservationFulfillment.delivery,
                      onTap: () => setState(
                        () => _fulfillment = ReservationFulfillment.delivery,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Quantity Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.quantityLabel,
                  style: Styles.text12BlackW700(context),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      color: primary,
                    ),
                    Text(
                      '$_quantity',
                      style: Styles.text16BlackW700(context),
                    ),
                    IconButton(
                      onPressed: _quantity < 5
                          ? () => setState(() => _quantity++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      color: primary,
                    ),
                  ],
                ),
              ],
            ),

            if (_fulfillment == ReservationFulfillment.delivery) ...[
              const SizedBox(height: 10),
              Text(
                l10n.deliveryAddressLabel,
                style: Styles.text12BlackW700(context),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  hintText: l10n.deliveryAddressHint,
                ),
              ),
            ],

            const SizedBox(height: 12),
            Text(
              l10n.notesForPharmacistLabel,
              style: Styles.text12BlackW700(context),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l10n.notesForPharmacistHint,
              ),
            ),
            const SizedBox(height: 16),

            // Total & Confirm
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalPriceLabel,
                  style: Styles.text14BlackW700(context),
                ),
                Text(
                  l10n.priceEgp(_estimatedTotal),
                  style: Styles.text16BlackW700(context).copyWith(
                    color: primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  PharmacyViewModel.instance.reserveMedicine(
                    pharmacy: widget.pharmacy,
                    medicine: widget.medicine,
                    quantity: _quantity,
                    fulfillment: _fulfillment,
                    deliveryAddress: _addressController.text,
                    notes: _notesController.text,
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(l10n.reservationConfirmedSnack),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                },
                child: Text(l10n.confirmReservationBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FulfillmentTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FulfillmentTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.14)
              : AppColors.lavenderCard(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? primary : AppColors.subtleBorder(context),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? primary : AppColors.textSecondary(context),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Styles.text11PrimaryW600(context).copyWith(
                  color: selected ? primary : AppColors.textPrimary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
