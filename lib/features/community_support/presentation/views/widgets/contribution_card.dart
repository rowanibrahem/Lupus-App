import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class ContributionCard extends StatelessWidget {
  const ContributionCard({
    super.key,
    required this.contribute,
  });

  final ContributionItem contribute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final badgeText = contribute.isLinkedToCharity
        ? l10n.tr('عبر ${contribute.communityName!}',
            'Via ${contribute.communityName!}')
        : l10n.tr('تبرع مباشر', 'Direct Donation');

    return Opacity(
      opacity: contribute.isDelivered ? 0.72 : 1.0,
      child: CustomCard(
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
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: contribute.isLinkedToCharity
                              ? AppColors.primary(context)
                                  .withValues(alpha: 0.12)
                              : AppColors.successBg(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badgeText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: contribute.isLinkedToCharity
                                ? AppColors.primary(context)
                                : AppColors.successText(context),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: contribute.isDelivered
                              ? AppColors.subtleBorder(context)
                              : AppColors.successBg(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          contribute.isDelivered
                              ? l10n.tr('تم التسليم ✓', 'Delivered ✓')
                              : l10n.tr('متاح', 'Available'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: contribute.isDelivered
                                ? AppColors.textSecondary(context)
                                : AppColors.successText(context),
                          ),
                        ),
                      ),
                    ],
                  ).paddingBottom(6),
                  Text(
                    contribute.title,
                    style: Styles.text14BlackW700(context),
                  ).paddingBottom(4),
                  Text(
                    contribute.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.text12GrayW400(context),
                  ).paddingBottom(6),
                  if (contribute.location != null &&
                      contribute.location!.trim().isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.red, size: 13),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            contribute.location!,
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
                          Routes.contributeDetails,
                          arguments: contribute,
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
      ),
    );
  }
}
