import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_contact_helper.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_details_header.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/contact_card.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/service_card.dart';

class CommunityDetailsView extends StatelessWidget {
  const CommunityDetailsView({super.key, required this.communityId});
  final String communityId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
      builder: (context, state) {
        final community = state.communityById(communityId);
        if (community == null) {
          return Scaffold(
            body: Center(
              child: Text(l10n.tr('الجمعية غير موجودة', 'Charity not found')),
            ),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              CommunityDetailsHeader(community),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tr('الخدمات المتاحة', 'Available Services'),
                        style: Styles.text14BlackW700(context),
                      ).paddingBottom(12),
                      _buildAvailableServices(context, community)
                          .paddingBottom(24),
                      Text(
                        l10n.tr('طرق التواصل', 'Contact Methods'),
                        style: Styles.text14BlackW700(context),
                      ).paddingBottom(12),
                      _buildContactMethods(context, community)
                          .paddingBottom(16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            Routes.charityChat,
                            arguments: {
                              'threadId': community.id,
                              'peerName': community.name,
                              'peerAvatar': community.logoAsset,
                              'isCharityChat': true,
                            },
                          ),
                          icon: Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: AppColors.primary(context),
                            size: 20,
                          ),
                          label: Text(
                            l10n.tr(
                              'محادثة مباشرة مع الجمعية',
                              'Direct Chat with Charity',
                            ),
                            style: Styles.text13WhiteW600(context).copyWith(
                              color: AppColors.primary(context),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppColors.primary(context),
                              width: 1.3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        Routes.activities,
                        arguments: {'communityId': community.id},
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.tr(
                                'الانتقال لحالات الدعم المادي',
                                'Go to Financial Support Cases',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Styles.text13WhiteW600(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContactMethods(BuildContext context, CommunityModel community) {
    final l10n = context.l10n;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: community.contactMethods.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final contact = community.contactMethods[index];
        return ContactCard(
          icon: contact.icon,
          label: contact.label,
          onTap: () {
            if (contact.type == ContactMethodType.phone) {
              CommunityContactHelper.makePhoneCall(
                context,
                phone: contact.label,
              );
            } else {
              CommunityContactHelper.copyContactValue(
                context,
                label: contact.type == ContactMethodType.email
                    ? l10n.tr('البريد الإلكتروني', 'Email')
                    : l10n.tr('الموقع الإلكتروني', 'Website'),
                value: contact.label,
              );
            }
          },
        );
      },
    );
  }

  Widget _buildAvailableServices(
      BuildContext context, CommunityModel community) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final ratio = constraints.maxWidth < 340 ? 2.2 : 2.6;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: community.availableServices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: ratio,
          ),
          itemBuilder: (context, index) {
            final service = community.availableServices[index];
            final isFinancial = service.targetTabIndex == 0;
            final localizedLabel = isFinancial
                ? l10n.tr('الدعم المادي', 'Financial Support')
                : l10n.tr('أدوية وتبرعات', 'Medicines & Donations');
            return ServiceCard(
              label: localizedLabel,
              icon: service.icon,
              onTap: () {
                if (isFinancial) {
                  Navigator.pushNamed(
                    context,
                    Routes.activities,
                    arguments: {'communityId': community.id},
                  );
                } else {
                  Navigator.pushNamed(
                    context,
                    Routes.communitySupport,
                    arguments: {
                      'initialMainTab': 1,
                      'initialDonationsSubTab': 1,
                    },
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
