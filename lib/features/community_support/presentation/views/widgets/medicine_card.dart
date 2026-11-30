import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.communityId,
    required this.medicine,
  });

  final String communityId;
  final MedicalNeedCase medicine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                Text(
                  medicine.title,
                  style: Styles.text14BlackW700(context),
                ).paddingBottom(6),
                Text(
                  medicine.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.text12GrayW400(context),
                ).paddingBottom(8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        Routes.medicineDetails,
                        arguments: {
                          'communityId': communityId,
                          'medicine': medicine,
                        },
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
