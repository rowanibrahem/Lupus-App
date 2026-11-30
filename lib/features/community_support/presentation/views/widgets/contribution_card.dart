import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class ContributionCard extends StatelessWidget {
  const ContributionCard({
    super.key,
    required this.communityId,
    required this.contribute,
  });

  final String communityId;
  final ContributionItem contribute;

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
            child: contribute.localImagePath != null
                ? Image.file(
                    File(contribute.localImagePath!),
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    contribute.image,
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
                  contribute.title,
                  style: Styles.text14BlackW700(context),
                ).paddingBottom(6),
                Text(
                  contribute.description,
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
                        Routes.contributeDetails,
                        arguments: {
                          'communityId': communityId,
                          'contribution': contribute,
                        },
                      ),
                      child: Text(
                        l10n.tr('عرض التفاصيل', 'View Details'),
                        style: Styles.text12WhiteW400(context),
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
