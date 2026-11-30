import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';

class ProgressBarWidget extends StatelessWidget {
  const ProgressBarWidget({
    super.key,
    required this.percent,
    required this.progress,
    required this.remaining,
    required this.financialSupport,
    this.isDetailsPage = false,
    this.isCompleted = false,
  });

  final int percent;
  final double progress;
  final String remaining;
  final String financialSupport;
  final bool isDetailsPage;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tr(
                'المبلغ المطلوب $financialSupport',
                'Target amount $financialSupport',
              ),
              style: isDetailsPage
                  ? Styles.text12BlackW700(context)
                  : Styles.text12GrayW400(context),
            ).paddingBottom(10),
            Row(
              spacing: 8,
              children: [
                Text(
                  '$percent%',
                  style: Styles.text11PrimaryW600(context).copyWith(
                    color: isCompleted
                        ? AppColors.successText(context)
                        : AppColors.primary(context),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.subtleBorder(context),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCompleted
                            ? AppColors.successColor
                            : AppColors.primary(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ).paddingBottom(8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            isCompleted
                ? l10n.tr(
                    'تم اكتمال المبلغ المطلوب 🤍',
                    'Target amount reached 🤍',
                  )
                : l10n.tr('باقي $remaining', 'Remaining $remaining'),
            style: Styles.text11GrayW500(context).copyWith(
              color: isCompleted ? AppColors.successText(context) : null,
            ),
          ),
        ).paddingBottom(12),
      ],
    );
  }
}
