import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/services/routes.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/activities_tab.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/activities_tab_list.dart';

class ActivitiesView extends StatefulWidget {
  const ActivitiesView({
    super.key,
    required this.communityId,
    this.initialTabIndex = 0,
  });

  final String communityId;
  final int initialTabIndex;

  @override
  State<ActivitiesView> createState() => _ActivitiesViewState();
}

class _ActivitiesViewState extends State<ActivitiesView> {
  late final ValueNotifier<int> _selectedTab;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedTab = ValueNotifier(widget.initialTabIndex.clamp(0, 2));
  }

  @override
  void dispose() {
    _selectedTab.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddScreen() async {
    final result = await Navigator.pushNamed(
      context,
      Routes.addDonation,
      arguments: {
        'communityId': widget.communityId,
        'initialTabIndex': _selectedTab.value,
      },
    );
    if (result is int && mounted) {
      _selectedTab.value = result.clamp(0, 2);
    }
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

        return Scaffold(
          appBar: CustomAppBar(
            title: l10n.tr(
              'الأنشطة والحالات المحتاجة',
              'Activities & Needed Cases',
            ),
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: isCharity
                ? l10n.tr('إضافة حالة جديدة', 'Add New Case')
                : l10n.tr('أضف تبرعك', 'Add Your Donation'),
            onPressed: _openAddScreen,
            shape: const CircleBorder(),
            backgroundColor: AppColors.primary(context),
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextFormField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: l10n.tr(
                      'ابحث عن حالة، دواء، أو مساهمة...',
                      'Search for a case, medicine, or contribution...',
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                            ? l10n.tr('وضع الجمعية (نشر حالات)',
                                'Charity Mode (Publish Cases)')
                            : l10n.tr('وضع المتبرع (إضافة مساهمة)',
                                'Donor Mode (Add Contribution)'),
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
              ActivitiesTab(selectedTab: _selectedTab).paddingBottom(8),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: Divider(color: AppColors.subtleBorder(context))
                    .paddingBottom(4),
              ),
              ActivitiesTabList(
                selectedTab: _selectedTab,
                community: community,
                searchQuery: _searchQuery,
              ),
            ],
          ),
        );
      },
    );
  }
}
