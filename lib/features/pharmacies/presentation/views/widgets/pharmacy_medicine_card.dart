import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';

class PharmacyMedicineCard extends StatelessWidget {
  final PharmacyMedicineModel medicine;
  final VoidCallback onAskPharmacist;
  final VoidCallback onReserve;

  const PharmacyMedicineCard({
    super.key,
    required this.medicine,
    required this.onAskPharmacist,
    required this.onReserve,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primary(context);
    final isAr = l10n.isArabic;

    Color statusBg;
    Color statusFg;
    String statusText;

    switch (medicine.availability) {
      case MedicineAvailability.inStock:
        statusBg = AppColors.successBg(context);
        statusFg = AppColors.successText(context);
        statusText = l10n.inStockBadge;
      case MedicineAvailability.lowStock:
        statusBg = AppColors.warningBg(context);
        statusFg = AppColors.warningText(context);
        statusText = l10n.lowStockBadge;
      case MedicineAvailability.outOfStock:
        statusBg = AppColors.errorBg(context);
        statusFg = AppColors.errorColor;
        statusText = l10n.outOfStockBadge;
    }

    final alternative = medicine.displayAlternative(isAr);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepBlue : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.indigoDark
              : primary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.medication_rounded,
                  color: primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.displayName(isAr),
                      style: Styles.text14BlackW700(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${medicine.scientificName} • ${medicine.strength}',
                      style: Styles.text11GrayW500(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.priceEgp(medicine.priceEgp),
                style: Styles.text14BlackW700(context).copyWith(
                  color: primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: Styles.text10BlackW600(context).copyWith(
                    color: statusFg,
                  ),
                ),
              ),
              if (medicine.requiresPrescription)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softSurface(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.subtleBorder(context),
                    ),
                  ),
                  child: Text(
                    l10n.prescriptionRequiredBadge,
                    style: Styles.text10GrayW500(context).copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ),
            ],
          ),
          if (alternative != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.swap_horiz_rounded,
                    size: 16,
                    color: primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.alternativeLabel(alternative),
                      style: Styles.text11PrimaryW600(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAskPharmacist,
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                  label: Text(
                    medicine.isAvailable
                        ? l10n.askAboutMedBtn
                        : l10n.notifyMeBtn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    textStyle: Styles.text12W500(context).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (medicine.isAvailable) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onReserve,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                    label: Text(
                      l10n.reserveMedBtn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      textStyle: Styles.text12W500(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
