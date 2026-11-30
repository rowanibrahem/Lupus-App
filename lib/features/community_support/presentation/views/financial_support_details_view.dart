import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/progress_bar.dart';

class FinancialSupportDetailsView extends StatelessWidget {
  const FinancialSupportDetailsView({
    super.key,
    required this.communityId,
    required this.caseId,
  });

  final String communityId;
  final String caseId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = AppColors.isDark(context);
    return BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
      builder: (context, state) {
        final item = state.financialCaseById(communityId, caseId);
        if (item == null) {
          return Scaffold(
            appBar: CustomAppBar(
              title: l10n.tr('تفاصيل الحالة', 'Case Details'),
            ),
            body: Center(
              child: Text(l10n.tr('الحالة غير موجودة', 'Case not found')),
            ),
          );
        }

        return Scaffold(
          appBar: CustomAppBar(
            title: l10n.tr(
              'الأنشطة والحالات المحتاجة',
              'Activities & Needed Cases',
            ),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.lavenderCard(context),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      isDark ? Border.all(color: AppColors.indigoDark) : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 230,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: item.localImagePath != null
                            ? Image.file(
                                File(item.localImagePath!),
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                item.image,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: Styles.text16BlackW700(context),
                          ).paddingBottom(10),
                          Text(
                            item.description,
                            style: Styles.text13GrayW400(context)
                                .copyWith(height: 1.6),
                          ).paddingBottom(24),
                          ProgressBarWidget(
                            percent: item.percent,
                            isDetailsPage: true,
                            financialSupport: item.formattedTarget,
                            progress: item.progress,
                            remaining: item.formattedRemaining,
                            isCompleted: item.isCompleted,
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: item.isCompleted
                                  ? null
                                  : () => Navigator.pushNamed(
                                        context,
                                        Routes.donationMethods,
                                        arguments: {
                                          'communityId': communityId,
                                          'caseId': item.id,
                                        },
                                      ),
                              child: Text(
                                item.isCompleted
                                    ? l10n.tr('تم اكتمال التبرع 🤍',
                                        'Donation Completed 🤍')
                                    : l10n.tr('تبرع الآن', 'Donate Now'),
                                style: Styles.text13WhiteW600(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
