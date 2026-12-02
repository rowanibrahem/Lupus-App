import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_medicine_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacy_chat_body.dart';

class PharmacyChatView extends StatelessWidget {
  final String pharmacyId;
  final PharmacyMedicineModel? initialMedicine;

  const PharmacyChatView({
    super.key,
    required this.pharmacyId,
    this.initialMedicine,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pharmacy = PharmacyViewModel.instance.getById(pharmacyId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBg(context),
        iconTheme: IconThemeData(color: AppColors.textPrimary(context)),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: pharmacy == null
            ? Text(l10n.chatPharmacistBtn)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pharmacy.displayName(l10n.isArabic),
                    style: Styles.text14BlackW700(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: pharmacy.isOpenNow
                              ? AppColors.successColor
                              : AppColors.grayColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          pharmacy.isOpenNow
                              ? '${pharmacy.displayPharmacist(l10n.isArabic)} • ${l10n.pharmacistOnlineStatus}'
                              : l10n.pharmacistOfflineStatus,
                          style: Styles.text10GrayW500(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
      body: pharmacy == null
          ? Center(child: Text(l10n.noPharmaciesFound))
          : PharmacyChatBody(
              pharmacy: pharmacy,
              initialMedicine: initialMedicine,
            ),
    );
  }
}
