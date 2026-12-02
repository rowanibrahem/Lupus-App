import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.medicine,
  });

  final MedicalNeedCase medicine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final badgeText = medicine.isLinkedToCharity
        ? medicine.organizationLabel
        : l10n.tr('طلب مباشر', 'Direct Request');

    return CustomCard(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: medicine.localImagePath != null
                ? Image.file(
                    File(medicine.localImagePath!),
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    medicine.image,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: medicine.urgency == CaseUrgency.urgent
                        ? AppColors.warningBg(context)
                        : AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: medicine.urgency == CaseUrgency.urgent
                          ? AppColors.warningText(context)
                          : AppColors.primary(context),
                    ),
                  ),
                ).paddingBottom(6),
                Text(
                  medicine.title,
                  style: Styles.text14BlackW700(context),
                ).paddingBottom(4),
                Text(
                  medicine.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.text12GrayW400(context),
                ).paddingBottom(6),
                if (medicine.location != null &&
                    medicine.location!.trim().isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.red, size: 13),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          medicine.location!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Styles.text12GrayBlueW500(context)
                              .copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ).paddingBottom(8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        Routes.medicineDetails,
                        arguments: medicine,
                      ),
                      child: Text(
                        l10n.tr('تواصل مع الحالة', 'Contact Case'),
                        style: Styles.text12WhiteW400(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
