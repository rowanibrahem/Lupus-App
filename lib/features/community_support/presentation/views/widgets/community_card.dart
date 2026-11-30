import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';

class CommunityCard extends StatelessWidget {
  const CommunityCard({super.key, required this.community});
  final CommunityModel community;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lavenderCard(context),
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.indigoDark) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            community.name,
            style: Styles.text12BlackW700(context),
          ).paddingBottom(6),
          Text(
            community.description,
            style: Styles.text12GrayW400(context),
          ).paddingBottom(8),
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.red,
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  community.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.text12GrayBlueW500(context),
                ),
              ),
            ],
          ).paddingBottom(12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  Routes.communityDetails,
                  arguments: community.id,
                );
              },
              child: Text(
                l10n.tr('اعرف المزيد', 'Learn More'),
                style: Styles.text13WhiteW600(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
