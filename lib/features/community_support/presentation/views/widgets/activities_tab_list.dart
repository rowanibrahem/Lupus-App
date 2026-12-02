import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/financial_support_card.dart';

class ActivitiesTabList extends StatelessWidget {
  const ActivitiesTabList({
    super.key,
    required this.community,
    this.searchQuery = '',
  });

  final CommunityModel community;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = searchQuery.trim().toLowerCase();
    final items = q.isEmpty
        ? community.financialSupports
        : community.financialSupports
            .where((item) =>
                item.title.toLowerCase().contains(q) ||
                item.description.toLowerCase().contains(q))
            .toList();

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.tr(
              'لا توجد حالات دعم مادي مطابقة',
              'No matching financial support cases',
            ),
            textAlign: TextAlign.center,
            style: Styles.text12GrayW400(context),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) => FinancialSupportCard(
        communityId: community.id,
        financialSupport: items[index],
      ),
    );
  }
}
