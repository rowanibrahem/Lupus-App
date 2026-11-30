import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/contribution_card.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/financial_support_card.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/medicine_card.dart';

class ActivitiesTabList extends StatelessWidget {
  const ActivitiesTabList({
    super.key,
    required ValueNotifier<int> selectedTab,
    required this.community,
    this.searchQuery = '',
  }) : _selectedTab = selectedTab;

  final ValueNotifier<int> _selectedTab;
  final CommunityModel community;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _selectedTab,
      builder: (context, selected, _) {
        return Expanded(
          child: switch (selected) {
            0 => _buildFinancialSupports(context),
            1 => _buildContributions(context),
            _ => _buildMedicines(context),
          },
        );
      },
    );
  }

  Widget _buildFinancialSupports(BuildContext context) {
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
      return _emptyState(
        context,
        l10n.tr('لا توجد حالات دعم مادي مطابقة',
            'No matching financial support cases'),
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

  Widget _buildContributions(BuildContext context) {
    final l10n = context.l10n;
    final q = searchQuery.trim().toLowerCase();
    final items = q.isEmpty
        ? community.contributions
        : community.contributions
            .where((item) =>
                item.title.toLowerCase().contains(q) ||
                item.description.toLowerCase().contains(q) ||
                (item.medicineName?.toLowerCase().contains(q) ?? false))
            .toList();

    if (items.isEmpty) {
      return _emptyState(
        context,
        l10n.tr(
          'لا توجد مساهمات حالياً، اضغط + لإضافة أول مساهمة',
          'No contributions yet. Tap + to add the first one',
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => ContributionCard(
        communityId: community.id,
        contribute: items[index],
      ),
    );
  }

  Widget _buildMedicines(BuildContext context) {
    final l10n = context.l10n;
    final q = searchQuery.trim().toLowerCase();
    final items = q.isEmpty
        ? community.medicines
        : community.medicines
            .where((item) =>
                item.title.toLowerCase().contains(q) ||
                item.description.toLowerCase().contains(q))
            .toList();

    if (items.isEmpty) {
      return _emptyState(
        context,
        l10n.tr(
          'لا توجد حالات أدوية أو تبرع بالدم مطابقة',
          'No matching medicine or blood donation cases',
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => MedicineCard(
        communityId: community.id,
        medicine: items[index],
      ),
    );
  }

  Widget _emptyState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Styles.text12GrayW400(context),
        ),
      ),
    );
  }
}
