import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_card.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/progress_bar.dart';

class FinancialSupportCard extends StatelessWidget {
  const FinancialSupportCard({
    super.key,
    required this.communityId,
    required this.financialSupport,
  });

  final String communityId;
  final FinancialSupportCase financialSupport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CustomCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: financialSupport.localImagePath != null
                ? Image.file(
                    File(financialSupport.localImagePath!),
                    width: double.infinity,
                    height: 160,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    financialSupport.image,
                    width: double.infinity,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
          ).paddingBottom(14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        financialSupport.title,
                        style: Styles.text14BlackW700(context),
                      ),
                    ),
                    if (financialSupport.isCompleted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.successBg(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.tr('مكتملة ✓', 'Completed ✓'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.successText(context),
                          ),
                        ),
                      ),
                  ],
                ).paddingBottom(4),
                ProgressBarWidget(
                  percent: financialSupport.percent,
                  financialSupport: financialSupport.formattedTarget,
                  progress: financialSupport.progress,
                  remaining: financialSupport.formattedRemaining,
                  isCompleted: financialSupport.isCompleted,
                ),
                _buildButtons(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: SizedBox(
            height: 42,
            child: OutlinedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                Routes.financialSupportDetails,
                arguments: {
                  'communityId': communityId,
                  'caseId': financialSupport.id,
                },
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.tr('تفاصيل الحالة', 'Case Details'),
                  style: Styles.text13WhiteW600(context)
                      .copyWith(color: AppColors.primary(context)),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 42,
            child: ElevatedButton(
              onPressed: financialSupport.isCompleted
                  ? null
                  : () => Navigator.pushNamed(
                        context,
                        Routes.donationMethods,
                        arguments: {
                          'communityId': communityId,
                          'caseId': financialSupport.id,
                        },
                      ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  financialSupport.isCompleted
                      ? l10n.tr('اكتمل التبرع', 'Funded')
                      : l10n.tr('تبرع الآن', 'Donate Now'),
                  style: Styles.text13WhiteW600(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
