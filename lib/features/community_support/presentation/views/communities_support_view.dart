import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/core/utils/widget_extensions.dart';
import 'package:lupus_app/features/community_support/data/models/community_models.dart';
import 'package:lupus_app/features/community_support/presentation/manager/community_support_cubit.dart';
import 'package:lupus_app/features/community_support/presentation/views/widgets/community_card.dart';

class CommunitiesSupportView extends StatefulWidget {
  const CommunitiesSupportView({super.key});

  @override
  State<CommunitiesSupportView> createState() => _CommunitiesSupportViewState();
}

class _CommunitiesSupportViewState extends State<CommunitiesSupportView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CommunityModel> _filterCommunities(List<CommunityModel> items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((c) {
      if (c.name.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          c.location.toLowerCase().contains(q)) {
        return true;
      }
      final inFinancial =
          c.financialSupports.any((f) => f.title.toLowerCase().contains(q));
      final inContributions = c.contributions.any((item) =>
          item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q));
      final inMedicines = c.medicines.any((m) =>
          m.title.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q));
      return inFinancial || inContributions || inMedicines;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.tr('الجمعيات والدعم المجتمعي', 'Charities & Community Support'),
      ),
      body: BlocBuilder<CommunitySupportCubit, CommunitySupportState>(
        builder: (context, state) {
          final filtered = _filterCommunities(state.communities);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  decoration: InputDecoration(
                    hintText: l10n.tr(
                      'ابحث عن جمعية أو نشاط...',
                      'Search for a charity or activity...',
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close,
                                color: AppColors.textSecondary(context),
                                size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : Icon(Icons.search,
                            color: AppColors.textSecondary(context)),
                  ),
                ).paddingBottom(20),
                Text(
                  l10n.tr('جمعيات موصى بها', 'Recommended Charities'),
                  style: Styles.text14BlackW700(context),
                ).paddingBottom(12),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            l10n.tr(
                              'لا توجد جمعيات مطابقة لبحثك',
                              'No charities match your search',
                            ),
                            style: Styles.text12GrayW400(context),
                          ),
                        )
                      : ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return CommunityCard(community: filtered[index]);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
