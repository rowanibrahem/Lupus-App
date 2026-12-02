import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/financial_support_card.dart';

class ActivitiesView extends StatefulWidget {
  const ActivitiesView({
    super.key,
    required this.communityId,
  });

  final String communityId;

  @override
  State<ActivitiesView> createState() => _ActivitiesViewState();
}

class _ActivitiesViewState extends State<ActivitiesView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddScreen() {
    Navigator.pushNamed(
      context,
      Routes.addDonation,
      arguments: {
        'communityId': widget.communityId,
        'isCharityContext': true,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
      builder: (context, state) {
        final community = state.communityById(widget.communityId);
        if (community == null) {
          return Scaffold(
            body: Center(
              child: Text(l10n.tr('الجمعية غير موجودة', 'Charity not found')),
            ),
          );
        }
        final isCharity = state.userRole == CommunityUserRole.charity;
        final q = _searchQuery.trim().toLowerCase();
        final financialItems = q.isEmpty
            ? community.financialSupports
            : community.financialSupports
                .where((item) =>
                    item.title.toLowerCase().contains(q) ||
                    item.description.toLowerCase().contains(q))
                .toList();

        return Scaffold(
          appBar: CustomAppBar(
            title: l10n.tr(
              'حالات الدعم المادي',
              'Financial Support Cases',
            ),
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: isCharity
                ? l10n.tr('إضافة حالة جديدة', 'Add New Case')
                : l10n.tr('أضف تبرعك للجمعية', 'Donate to Charity'),
            onPressed: _openAddScreen,
            shape: const CircleBorder(),
            backgroundColor: AppColors.primary(context),
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Search Bar ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextFormField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: l10n.tr(
                      'ابحث في حالات الدعم المادي...',
                      'Search financial support cases...',
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close,
                                color: AppColors.textSecondary(context),
                                size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : Icon(Icons.search,
                            color: AppColors.textSecondary(context)),
                  ),
                ),
              ),

              // ── Charity Name + Role Switcher ────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Icon(
                      isCharity
                          ? Icons.verified_outlined
                          : Icons.volunteer_activism_outlined,
                      size: 16,
                      color: AppColors.primary(context),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isCharity
                            ? l10n.tr('وضع الجمعية (نشر حالة دعم مادي)',
                                'Charity Mode (Publish Financial Case)')
                            : l10n.tr('الدعم المادي — ${community.name}',
                                'Financial Support — ${community.name}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Styles.text11PrimaryW600(context),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<CommunitySupportCubit>().toggleUserRole(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        isCharity
                            ? l10n.tr('تبديل لمتبرع', 'Switch to Donor')
                            : l10n.tr('تبديل لجمعية', 'Switch to Charity'),
                        style: Styles.text11PrimaryW600(context).copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Divider(color: AppColors.subtleBorder(context)),
              ),

              // ── Financial Support List ──────────────────────
              Expanded(
                child: financialItems.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.tr(
                              'لا توجد حالات دعم مادي مطابقة حالياً',
                              'No matching financial support cases',
                            ),
                            textAlign: TextAlign.center,
                            style: Styles.text12GrayW400(context),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
                        itemCount: financialItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) => FinancialSupportCard(
                          communityId: community.id,
                          financialSupport: financialItems[index],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
